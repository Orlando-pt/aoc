package days

class Day12 : Day(12) {
    override fun partOne(): Any {
        val regions = parseRegions(inputList)

        // The way it works fast for this specific input:
        // Just calculate the number of shapes needed, multiply that with the shape size
        // (always 3x3) and check if the region size is greater than or equal to that
        // minimum needed area.
        return regions.sumOf {
            val nrOfShapes = it.quantities.sum()
            val minAreaNeeded = 9 * nrOfShapes
            val regionArea = it.width * it.height

            if (regionArea >= minAreaNeeded) 1 else 0
        }
    }

    override fun partTwo(): Any = 0

    private fun parseRegions(inputList: List<String>): List<Region> =
        inputList
            .filter {
                it.contains("x")
            }.map { line ->
                val width = line.substringBefore("x").toInt()
                val height = line.substringAfter("x").substringBefore(":").toInt()
                val quantities =
                    line
                        .substringAfter(":")
                        .trim()
                        .split(" ")
                        .map { it.toInt() }
                        .toIntArray()
                Region(width, height, quantities)
            }

    private data class Region(
        val width: Int,
        val height: Int,
        val quantities: IntArray,
    )
}
