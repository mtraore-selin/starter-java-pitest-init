package com.example;

public class SolveQuadratic {

    /**
     * Solves ax² + bx + c = 0 and returns 0, 1, or 2 real solutions.
     */
    public static double[] solve(double a, double b, double c) {
        if (a == 0) {
            if (b == 0) {
                return new double[0];
            }
            return new double[] { -c / b };
        }

        double d = b * b - 4 * a * c;

        if (d < 0) {
            return new double[0];
        }

        if (d == 0) {
            return new double[] { -b / (2 * a) };
        }

        double sqrt = Math.sqrt(d);
        return new double[] {
            (-b + sqrt) / (2 * a),
            (-b - sqrt) / (2 * a)
        };
    }
}
