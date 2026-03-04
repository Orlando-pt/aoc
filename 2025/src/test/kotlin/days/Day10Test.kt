package days

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class Day10Test {

    private val day = Day10()

    @Test
    fun testPartOne() {
        assertThat(day.partOne()).isEqualTo(7)
    }

    @Test
    fun testPartTwo() {
        assertThat(day.partTwo()).isEqualTo(33)
    }
}
