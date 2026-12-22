package pk.edu.comsats.csc418;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** Tests for the personal formula score = x * 8 + 1 (N = 222). */
class ScoreTest {

    private HttpServer server;

    @BeforeEach
    void startServer() throws IOException {
        // Port 0 = any free port. Jenkins already uses 8080 on the build machine.
        server = App.createServer(0, "FA23-BSE-222");
        server.start();
    }

    @AfterEach
    void stopServer() {
        server.stop(0);
    }

    private HttpResponse<String> get(String path) throws IOException, InterruptedException {
        URI uri = URI.create("http://localhost:" + server.getAddress().getPort() + path);
        return HttpClient.newHttpClient()
                .send(HttpRequest.newBuilder(uri).build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void scoreOfFiveIsFortyOne() {
        assertEquals(41, new Calculator().score(5));
    }

    @Test
    void scoreOfZeroIsTheConstant() {
        assertEquals(1, new Calculator().score(0));
    }

    @Test
    void scoreWorksForNegativeNumbers() {
        assertEquals(-15, new Calculator().score(-2));
    }

    @Test
    void endpointReturnsScore() throws Exception {
        HttpResponse<String> res = get("/score?x=10");
        assertEquals(200, res.statusCode());
        assertEquals("81", res.body().trim());
    }

    @Test
    void missingXReturns400() throws Exception {
        assertEquals(400, get("/score").statusCode());
    }

    @Test
    void nonNumericXReturns400() throws Exception {
        assertEquals(400, get("/score?x=abc").statusCode());
    }
}
