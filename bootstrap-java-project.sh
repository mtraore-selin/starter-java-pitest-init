#!/bin/bash

set -e

# -------------------------------------
# Helper functions
# -------------------------------------
log() { echo -e "\033[1;32m[INFO]\033[0m $1"; }
err() { echo -e "\033[1;31m[ERROR]\033[0m $1"; exit 1; }

# -------------------------------------
# Create project structure
# -------------------------------------
log "Creating Java project structure..."

mkdir -p src/main/java/com/example || err "Failed to create src/main structure"
mkdir -p src/test/java/com/example || err "Failed to create src/test structure"

# -------------------------------------
# .gitignore
# -------------------------------------
log "Generating .gitignore..."

cat <<EOF > .gitignore
/build/
.gradle/
out/
*.iml
/.idea/
/target/
*.class
EOF

# -------------------------------------
# build.gradle (Groovy DSL, Java 21 + PIT)
# -------------------------------------
log "Generating build.gradle (Groovy DSL)..."

cat <<'EOF' > build.gradle
plugins {
    id 'java'
    id 'info.solidsoft.pitest' version '1.15.0'
}

group = 'com.example'
version = '1.0.0'

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(21)
    }
}

repositories {
    mavenCentral()
}

dependencies {
    testImplementation 'org.junit.jupiter:junit-jupiter:5.10.2'
}

test {
    useJUnitPlatform()
}

pitest {
    junit5PluginVersion = '1.2.0'
    pitestVersion = '1.15.0'

    threads = 4
    targetClasses = ['com.example.*']
    targetTests = ['com.example.*']

    mutationThreshold = 90
    coverageThreshold = 70

    outputFormats = ['HTML']
}
EOF

# -------------------------------------
# SolveQuadratic.java
# -------------------------------------
log "Creating SolveQuadratic.java..."

cat <<'EOF' > src/main/java/com/example/SolveQuadratic.java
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
EOF

# -------------------------------------
# JUnit Tests
# -------------------------------------
log "Creating SolveQuadraticTest.java..."

cat <<'EOF' > src/test/java/com/example/SolveQuadraticTest.java
package com.example;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class SolveQuadraticTest {

    @Test
    void solvesTwoRoots() {
        double[] roots = SolveQuadratic.solve(1, -3, 2); // x² - 3x + 2 = 0 → roots: 1, 2
        assertEquals(2, roots.length);
        // Order is [2, 1] based on formula
        assertEquals(2.0, roots[0], 1e-9);
        assertEquals(1.0, roots[1], 1e-9);
    }

    @Test
    void solvesOneRoot() {
        double[] roots = SolveQuadratic.solve(1, -2, 1); // (x - 1)² = 0
        assertEquals(1, roots.length);
        assertEquals(1.0, roots[0], 1e-9);
    }

    @Test
    void noRealRoots() {
        double[] roots = SolveQuadratic.solve(1, 1, 1); // discriminant < 0
        assertEquals(0, roots.length);
    }

    @Test
    void solvesLinearEquation() {
        double[] roots = SolveQuadratic.solve(0, 4, 2); // 4x + 2 = 0 → x = -0.5
        assertEquals(1, roots.length);
        assertEquals(-0.5, roots[0], 1e-9);
    }

    @Test
    void handlesDegenerateNoSolution() {
        double[] roots = SolveQuadratic.solve(0, 0, 5); // 5 = 0 → no solution
        assertEquals(0, roots.length);
    }

    @Test
    void handlesDegenerateInfiniteSolutionsAsNoSolution() {
        double[] roots = SolveQuadratic.solve(0, 0, 0); // 0 = 0 → infinitely many, treated as 0
        assertEquals(0, roots.length);
    }
}
EOF

# -------------------------------------
# Gradle wrapper
# -------------------------------------
log "Installing Gradle wrapper (this may download Gradle)..."

gradle wrapper || err "Gradle wrapper installation failed"

# -------------------------------------
# Done!
# -------------------------------------
log "Java 21 project (Gradle Groovy + JUnit 5 + PIT) generated successfully! 🎉"

echo ""
echo "👉 Run tests:"
echo "   ./gradlew test"
echo ""
echo "👉 Run mutation testing:"
echo "   ./gradlew pitest"
echo ""
echo "👉 Mutation report will be generated in:"
echo "   build/reports/pitest/"
echo ""
