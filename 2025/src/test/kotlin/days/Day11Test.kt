package days

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class Day11Test {

    @Test
    fun testPartOne() {
        val day = Day11(true)
        assertThat(day.partOne()).isEqualTo(5L)
    }

    @Test
    fun testPartTwo() {
        val day = Day11(false)
        assertThat(day.partTwo()).isEqualTo(2L)
    }
}
