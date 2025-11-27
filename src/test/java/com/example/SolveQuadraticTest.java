package com.example;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class SolveQuadraticTest {

    @Test
    void solvesTwoRoots() {
        // x² - 3x + 2 = 0 → roots: 1 and 2
        double[] roots = SolveQuadratic.solve(1, -3, 2);
        assertEquals(2, roots.length);
        // With the standard formula, order is [2, 1]
        assertEquals(2.0, roots[0], 1e-9);
        assertEquals(1.0, roots[1], 1e-9);
    }

    @Test
    void solvesTwoRootsWithNonUnitA() {
        // 2x² + 3x - 2 = 0 → roots: 0.5 and -2
        // This specifically stresses: discriminant and division by (2 * a) with a != 1
        double[] roots = SolveQuadratic.solve(2, 3, -2);
        assertEquals(2, roots.length);
        assertEquals(0.5, roots[0], 1e-9);
        assertEquals(-2.0, roots[1], 1e-9);
    }

    @Test
    void solvesOneRoot() {
        // x² - 2x + 1 = 0 → (x - 1)² = 0 → root: 1
        double[] roots = SolveQuadratic.solve(1, -2, 1);
        assertEquals(1, roots.length);
        assertEquals(1.0, roots[0], 1e-9);
    }

    @Test
    void solvesOneRootWithNonUnitA() {
        // 2x² + 4x + 2 = 0 → (x + 1)² = 0 → root: -1
        // This kills mutants that change 2 * a into 2 / a in the single-root branch
        double[] roots = SolveQuadratic.solve(2, 4, 2);
        assertEquals(1, roots.length);
        assertEquals(-1.0, roots[0], 1e-9);
    }

    @Test
    void noRealRoots() {
        // x² + x + 1 = 0 → discriminant < 0 → no real roots
        double[] roots = SolveQuadratic.solve(1, 1, 1);
        assertEquals(0, roots.length);
    }

    @Test
    void solvesLinearEquation() {
        // 0·x² + 4x + 2 = 0 → 4x + 2 = 0 → x = -0.5
        double[] roots = SolveQuadratic.solve(0, 4, 2);
        assertEquals(1, roots.length);
        assertEquals(-0.5, roots[0], 1e-9);
    }

    @Test
    void handlesDegenerateNoSolution() {
        // 0·x² + 0·x + 5 = 0 → 5 = 0 → no solution
        double[] roots = SolveQuadratic.solve(0, 0, 5);
        assertEquals(0, roots.length);
    }

    @Test
    void handlesDegenerateInfiniteSolutionsAsNoSolution() {
        // 0·x² + 0·x + 0 = 0 → 0 = 0 → infinite solutions
        // By design, we treat this as "no concrete solution"
        double[] roots = SolveQuadratic.solve(0, 0, 0);
        assertEquals(0, roots.length);
    }
}
