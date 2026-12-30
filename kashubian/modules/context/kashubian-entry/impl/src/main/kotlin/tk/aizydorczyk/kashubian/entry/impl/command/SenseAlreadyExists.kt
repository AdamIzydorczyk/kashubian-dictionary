package tk.aizydorczyk.kashubian.entry.impl.command

import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryQuestions
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * D11's `SenseAlreadyExists`: a create that describes a sense the dictionary already has answers
 * with the ids of the senses that say it — it is not refused, and nothing is silently reused.
 *
 * An editor typing a definition is the one place this plan can stop a duplicate before it is
 * written; P2's merge measured what happens when it is not stopped. But the match is a
 * *question*, not a decision: "rëba (ryba)" and "rëba" may be one sense or two, and that is what
 * the editor's did-you-mean list is for — it offers the existing senses as things to link instead
 * (a `senseId` on the next payload), and the editor can ignore it and mean a new sense. So the
 * write goes ahead, and the ids ride along in the response.
 *
 * Two things about the ask, both D2's:
 *  * only a link that *describes* a sense is asked about — a link naming a sense by id chose one
 *    on purpose, and a create that links a sense cannot be unaware that it exists;
 *  * the key is the Polish definition text, verbatim or once case and spacing are folded
 *    (`KashubianEntryQuestions.senseIdsByDefinitionText`). A sense described in another language
 *    only has no key to ask with; guessing across languages would be a different claim.
 *
 * It is asked before the write, so the answer can never name a sense this very write is making —
 * and it is asked only of creates: an update that edits the sense at a position is editing an
 * existing sense, which is what sharing one means (D7).
 */
@Component
internal class SenseAlreadyExists(private val questions: KashubianEntryQuestions) {

    fun senseIdsAlreadyStating(draft: KashubianEntryDraft): List<Long> =
            draft.meanings.mapNotNull { it.sense }
                    .mapNotNull { it.definition.polishText() }
                    .flatMap { questions.senseIdsByDefinitionText(it) }
                    .distinct()
                    .sorted()

    private fun LocalizedText?.polishText(): String? =
            this?.text(DictionaryTextLanguage.POLISH)?.takeIf { it.isNotBlank() }
}
