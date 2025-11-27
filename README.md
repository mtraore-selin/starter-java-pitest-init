# solve-quadratic (Java · Gradle · JUnit 5 · PIT)


Small reference project that implements a **quadratic equation solver** in Java:

> Solve: **a·x² + b·x + c = 0**

with:

- ✅ **Java 21**
- ✅ **Gradle** (Groovy DSL)
- ✅ **JUnit 5** for unit testing
- ✅ **PIT** (pitest) for mutation testing

The goal is to demonstrate a clean implementation and a test suite strong enough to kill most arithmetic / branching mutants on the solver.

---

## 1. Requirements

- **Java**: 21 (JDK 21+)
- **Gradle**: you can use the wrapper (`./gradlew`) shipped with the project
- Optional: an IDE such as IntelliJ IDEA or VS Code with Java support

---

## 2. Project structure

```text
java-solve-quadratic/
├─ build.gradle          # Gradle build (Groovy DSL, Java + JUnit + PIT)
├─ settings.gradle
├─ gradlew              # Gradle wrapper script (Unix)
├─ gradlew.bat          # Gradle wrapper script (Windows)
├─ gradle/
│  └─ wrapper/
│     ├─ gradle-wrapper.jar
│     └─ gradle-wrapper.properties
├─ src/
│  ├─ main/
│  │  └─ java/
│  │     └─ com/
│  │        └─ example/
│  │           └─ SolveQuadratic.java
│  └─ test/
│     └─ java/
│        └─ com/
│           └─ example/
│              └─ SolveQuadraticTest.java
└─ README.md
````

---

## 3. The solver: `SolveQuadratic`

`src/main/java/com/example/SolveQuadratic.java`:

* Public API:

```java
public class SolveQuadratic {

    /**
     * Solve a quadratic equation a·x² + b·x + c = 0.
     *
     * Behavior:
     *  - a ≠ 0 : regular quadratic
     *  - a = 0 : falls back to linear equation b·x + c = 0
     *  - No real roots → empty array
     *
     * @return double[] with 0, 1 or 2 real solutions.
     */
    public static double[] solve(double a, double b, double c) {
        // Linear / degenerate case
        if (a == 0.0) {
            if (b == 0.0) {
                // Equation reduces to c = 0
                //  c != 0 → no solution
                //  c == 0 → infinite solutions
                // By design, we return [] in both cases.
                return new double[0];
            }
            // Linear: b·x + c = 0 → x = -c / b
            return new double[] { -c / b };
        }

        // Quadratic case
        double discriminant = b * b - 4.0 * a * c;

        if (discriminant < 0.0) {
            // No real roots
            return new double[0];
        }

        if (discriminant == 0.0) {
            // One repeated root: x = -b / (2a)
            return new double[] { -b / (2.0 * a) };
        }

        // Two distinct real roots
        double sqrtD = Math.sqrt(discriminant);
        double x1 = (-b + sqrtD) / (2.0 * a);
        double x2 = (-b - sqrtD) / (2.0 * a);

        // Deterministic order: larger root first (helps with testing/mutation)
        if (x1 >= x2) {
            return new double[] { x1, x2 };
        }
        return new double[] { x2, x1 };
    }
}
```

---

## 4. Tests: `SolveQuadraticTest`

`src/test/java/com/example/SolveQuadraticTest.java` contains **JUnit 5** tests that cover:

* Quadratic equations (`a ≠ 0`)

    * Discriminant > 0 → two distinct real roots
    * Discriminant = 0 → exactly one real root
    * Discriminant < 0 → no real roots
* Linear equations (`a = 0, b ≠ 0`)

    * Positive and negative `b`
* Degenerate equations (`a = 0, b = 0`)

    * `c ≠ 0` → no solution
    * `c = 0` → infinite solutions (treated as “no concrete roots” → `[]`)

The tests also use a small helper for comparing doubles with a tolerance to avoid flaky floating-point assertions.

---

## 5. Gradle build (Java 21, JUnit 5, PIT)

The `build.gradle` (Groovy DSL) is configured to:

* Use **Java 21** (`sourceCompatibility` / `targetCompatibility`)
* Use **JUnit Jupiter** for tests
* Use **PIT** (`info.solidsoft.pitest` plugin) with a `pitest` task

Typical fragments (for reference):

```groovy
plugins {
    id 'java'
    id 'info.solidsoft.pitest' version '1.15.0'
}

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(21)
    }
}

repositories {
    mavenCentral()
}

dependencies {
    testImplementation 'org.junit.jupiter:junit-jupiter:5.11.0'
}

test {
    useJUnitPlatform()
}

pitest {
    targetClasses = ['com.example.*']
    targetTests = ['com.example.*Test']
    junit5PluginVersion = '1.2.1'
    threads = 4
    outputFormats = ['HTML', 'XML']
    mutationThreshold = 90
}
```

> You can adjust `mutationThreshold`, `threads`, or `targetClasses`/`targetTests` as needed.

---

## 6. Running tests

From the project root:

```bash
# Unix / macOS
./gradlew test

# Windows (PowerShell or CMD)
gradlew test
```

You should see JUnit tests for `SolveQuadraticTest` pass successfully.

---

## 7. Running mutation testing (PIT)

To run PIT mutation tests:

```bash
# Unix / macOS
./gradlew pitest

# Windows
gradlew pitest
```

After the run completes, open the HTML report, typically located at:

```text
build/reports/pitest/index.html
```

The report shows:

* Overall mutation score
* Which lines and mutants were killed / survived
* Which tests were responsible for killing each mutant

---

## 8. How the mutation score is improved

The test suite is written to catch common PIT arithmetic and conditional mutants, for example:

* Changing `b * b - 4 * a * c` into `b * b + 4 * a * c`
* Replacing divisions by multiplications (e.g. `-c / b` → `-c * b`)
* Negating conditions (`d < 0` → `d >= 0`)
* Flipping comparison boundaries
* Replacing return values

If some mutants still survive, they are usually:

* Equivalent mutants (no observable difference at runtime), or
* Mutants in edge cases you may choose not to test explicitly (and accept a slightly lower mutation score).

---

## 9. Useful Gradle commands

```bash
# Clean build outputs
./gradlew clean

# Run unit tests
./gradlew test

# Run mutation testing
./gradlew pitest

# Run tests with more logging
./gradlew test --info

# Show all available tasks
./gradlew tasks
```

---

## 10. Extending the project


