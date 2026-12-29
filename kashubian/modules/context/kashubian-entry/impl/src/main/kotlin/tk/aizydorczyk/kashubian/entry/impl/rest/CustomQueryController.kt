package tk.aizydorczyk.kashubian.entry.impl.rest

import io.swagger.v3.oas.annotations.tags.Tag
import org.springframework.validation.annotation.Validated
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import tk.aizydorczyk.kashubian.entry.impl.query.WordOfTheDayFinder

@RestController
@RequestMapping("custom-query")
@Validated
@Tag(name = "Custom Query")
internal class CustomQueryController(
        val wordOfTheDayFinder: WordOfTheDayFinder) {

    // no `variation-example/{partOfSpeechSubType}`: it answered a fake EasyRandom paradigm because
    // a client could not see the shape of a paradigm anywhere. A paradigm is rows now, and its shape
    // is data - `wordFormSlots` of an entry, generated from the model classes (VARIATION_PLAN.md F7,
    // F3) - so there is nothing left to exemplify.

    @GetMapping("word-of-the-day")
    fun findWordOfTheDay() = wordOfTheDayFinder.find()
}