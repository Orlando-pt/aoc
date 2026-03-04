package days

import kotlin.math.min
import kotlin.math.pow

class Day10 : Day(10) {
    private lateinit var buttons: List<List<Int>>
    private lateinit var joltageRequirements: List<Int>
    private lateinit var buttonInfluences: Array<Array<Boolean>>
    private lateinit var lightPatternToNrPresses: MutableMap<List<Boolean>, Int>
    private lateinit var joltageIncrToNrPresses: MutableMap<List<Int>, Int>

    override fun partOne(): Any {
        return inputList.sumOf { line ->
            val parts = line.split(" ")
            val diagram = parts.first().substring(1, parts.first().lastIndex)
                .replace("#", "1")
                .replace(".", "0")
                .reversed()
                .toInt(2)

            val buttons = parts.subList(1, parts.lastIndex).map { schematic ->
                schematic.substring(1, schematic.lastIndex)
                    .split(",")
                    .fold(0) { mask, button -> mask or (1 shl button.toInt()) }
            }

            minPresses(diagram, buttons)
        }
    }

    override fun partTwo(): Any {
        return inputList.sumOf { line ->
            parse(line)
            calculatePatterns()
            getNrOfPressesForVoltages(joltageRequirements, mutableMapOf())
        }
    }

    private fun minPresses(diagram: Int, buttons: List<Int>): Int {
        val seen = mutableSetOf<Int>()
        val queue = ArrayDeque<Pair<Int, Int>>()
        queue.addLast(Pair(0, 0))

        while (queue.isNotEmpty()) {
            val (state, count) = queue.removeFirst()

            if (state !in seen) {
                if (state == diagram) {
                    return count
                }

                seen.add(state)
                val newCount = count + 1
                val newStates = buttons.map { Pair(state xor it, newCount) }
                queue.addAll(newStates)
            }
        }

        throw Exception("Invalid application state: Result not found.")
    }

    private fun getNrOfPressesForVoltages(
        current: List<Int>,
        memoMap: MutableMap<List<Int>, Int>
    ): Int {
        if (current.all { it == 0 }) {
            return 0
        }
        memoMap[current]?.let { return it }

        var result = Int.MAX_VALUE

        for ((pattern, presses) in joltageIncrToNrPresses) {
            if (isValid(current, pattern)) {

                val newGoal = MutableList(current.size) { 0 }

                for (i in pattern.indices) {
                    newGoal[i] = (current[i] - pattern[i]) / 2
                }

                val nr = getNrOfPressesForVoltages(newGoal, memoMap)
                if (nr < Int.MAX_VALUE) {
                    result = min(result, presses + (2 * nr))
                }
            }
        }

        memoMap[current] = result
        return result
    }

    private fun isValid(current: List<Int>, pattern: List<Int>): Boolean {
        for (i in pattern.indices) {
            val incr = pattern[i]
            val cur = current[i]

            if (!(incr <= cur && incr % 2 == cur % 2)) {
                return false
            }
        }

        return true
    }

    private fun calculatePatterns() {
        val nrPatterns = 2.0.pow(buttons.size).toInt()

        lightPatternToNrPresses = mutableMapOf()
        joltageIncrToNrPresses = mutableMapOf()

        for (i in 0 until nrPatterns) {

            val lightPattern = MutableList(joltageRequirements.size) { false }
            val joltageIncreases = MutableList(joltageRequirements.size) { 0 }

            val binary = getBinaryRepresentation(i, buttons.size)
            var nrButtonsPressed = 0

            for (buttonNr in binary.indices) {
                if (binary[buttonNr] == '1') {

                    val influence = buttonInfluences[buttonNr]

                    for (k in influence.indices) {
                        if (influence[k]) {
                            lightPattern[k] = !lightPattern[k]
                            joltageIncreases[k] = joltageIncreases[k] + 1
                        }
                    }
                    nrButtonsPressed++
                }
            }

            val existingLight = lightPatternToNrPresses[lightPattern]
            if (existingLight == null || existingLight > nrButtonsPressed) {
                lightPatternToNrPresses[lightPattern.toList()] = nrButtonsPressed
            }

            val existingJoltage = joltageIncrToNrPresses[joltageIncreases]
            if (existingJoltage == null || existingJoltage > nrButtonsPressed) {
                joltageIncrToNrPresses[joltageIncreases.toList()] = nrButtonsPressed
            }
        }
    }

    private fun parse(line: String) {
        val buttonsString = line.substringAfter("]").substringBefore("{").trim()
        val joltageReqsString = line.substringAfter("{").substringBefore("}")

        buttons = buttonsString.split(" ")
            .map { splitButton ->
                splitButton
                    .substring(1, splitButton.length - 1)
                    .split(",")
                    .map { it.toInt() }
            }

        joltageRequirements = joltageReqsString
            .split(",")
            .map { it.toInt() }

        buttonInfluences = Array(buttons.size) { i ->
            Array(joltageRequirements.size) { false }.apply {
                for (j in buttons[i]) {
                    this[j] = true
                }
            }
        }
    }

    private fun getBinaryRepresentation(i: Int, buttonsSize: Int): String {
        val sb = StringBuilder(i.toString(2)).reverse()
        while (sb.length < buttonsSize) {
            sb.append('0')
        }
        return sb.toString().substring(0, buttonsSize)
    }
}
