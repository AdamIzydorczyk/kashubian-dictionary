package tk.aizydorczyk.kashubian.entry.impl.query

import tools.jackson.databind.node.ObjectNode
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType

@Component
internal class VariationBySubtypeFinder(val exampleVariationsGenerator: ExampleVariationsGenerator) {
    fun find(subType: PartOfSpeechSubType): ObjectNode? {
        val exampleBySubtype: Map<String, ObjectNode?> = exampleVariationsGenerator.exampleBySubtype()
        return exampleBySubtype[subType.name]
    }
}

