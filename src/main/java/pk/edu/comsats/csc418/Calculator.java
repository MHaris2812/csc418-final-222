package pk.edu.comsats.csc418;

public class Calculator {

    static final int SCORE_K = 8;
    static final int SCORE_C = 1;

    public int add(int a, int b) {
        return a + b;
    }

    public int subtract(int a, int b) {
        return a - b;
    }

    public int multiply(int a, int b) {
        return a * b;
    }

    public int divide(int a, int b) {
        if (b == 0) {
            throw new IllegalArgumentException("Cannot divide by zero");
        }
        return a / b;
    }

    /**
     * Personal formula for FA23-BSE-222 (N = 222): score = x * K + C.
     * K = (222 mod 9) + 2 = 8 and C = 222 mod 13 = 1.
     * The "Exact" methods throw an error instead of silently overflowing.
     */
    public int score(int x) {
        return Math.addExact(Math.multiplyExact(x, SCORE_K), SCORE_C);
    }
}
