package util

import java.io.File

object InputReader {
    fun getInputAsString(day: Int): String = fromResources(day).readText()

    fun getInputAsList(
        day: Int,
        partOne: Boolean?,
    ): List<String> = fromResources(day, partOne).readLines()

    private fun fromResources(
        day: Int,
        partOne: Boolean? = null,
    ): File {
        if (partOne == null) {
            return File(javaClass.classLoader.getResource("input_day_$day.txt").toURI())
        }

        if (partOne) {
            return File(javaClass.classLoader.getResource("input_day_${day}_part1.txt").toURI())
        }

        return File(javaClass.classLoader.getResource("input_day_${day}_part2.txt").toURI())
    }
}
