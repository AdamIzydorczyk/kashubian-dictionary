package tk.aizydorczyk.kashubian.entry.impl.rest

import tools.jackson.databind.node.ObjectNode
import io.swagger.v3.oas.annotations.tags.Tag
import org.springframework.validation.annotation.Validated
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.entry.impl.query.VariationBySubtypeFinder
import tk.aizydorczyk.kashubian.entry.impl.query.WordOfTheDayFinder

@RestController
@RequestMapping("custom-query")
@Validated
@Tag(name = "Custom Query")
internal class CustomQueryController(
        val variationBySubtypeFinder: VariationBySubtypeFinder,
        val wordOfTheDayFinder: WordOfTheDayFinder) {

    @GetMapping("variation-example/{partOfSpeechSubType}")
    fun getVariationExampleBySubType(@PathVariable partOfSpeechSubType: PartOfSpeechSubType): ObjectNode? =
            variationBySubtypeFinder.find(partOfSpeechSubType)

    @GetMapping("word-of-the-day")
    fun findWordOfTheDay() = wordOfTheDayFinder.find()
}