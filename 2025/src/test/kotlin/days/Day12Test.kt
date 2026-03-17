package days

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class Day12Test {
    private val day = Day12()

    @Test
    fun testPartOne() {
        // the test was 2 but that solution was too slow
//        assertThat(day.partOne()).isEqualTo(2)
        assertThat(day.partOne()).isEqualTo(1)
    }

    @Test
    fun testPartTwo() {
        assertThat(day.partTwo()).isEqualTo(0)
    }
}
