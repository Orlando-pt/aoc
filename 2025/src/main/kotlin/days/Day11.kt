package days

class Day11(
    partOne: Boolean? = null,
) : Day(11, partOne) {
    override fun partOne(): Any = countPaths(START, END, parseInput(inputList), mutableMapOf())

    override fun partTwo(): Any {
        val devices = parseInput(inputList)

        val fftPaths = countPaths(SVR, FFT, devices, mutableMapOf())
        val dacPaths = countPaths(FFT, DAC, devices, mutableMapOf())
        val outPaths = countPaths(DAC, END, devices, mutableMapOf())

        return fftPaths * dacPaths * outPaths
    }

    private fun countPaths(
        current: String,
        finish: String,
        devices: Map<String, List<String>>,
        memo: MutableMap<String, Long>,
    ): Long {
        if (finish != END && current == END) {
            return 0
        } else if (current == finish) {
            return 1
        } else {
            if (memo.containsKey(current)) {
                return memo.getValue(current)
            }

            val total = devices.getValue(current).sumOf { countPaths(it, finish, devices, memo) }
            memo[current] = total
            return total
        }
    }

    private fun parseInput(input: List<String>): Map<String, List<String>> =
        inputList.associate {
            val (device, outputs) = it.split(":")
            val outputList = outputs.trim().split(" ")

            device to outputList
        }

    private companion object {
        const val START = "you"
        const val END = "out"
        const val SVR = "svr"
        const val DAC = "dac"
        const val FFT = "fft"
    }
}
