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
 * It is asked before the write, so the answer can never name a sense this very write is making.
 *
 * It is asked of an update too, and that is where the editor actually writes: the edit page saves
 * every meaning in one payload, so a meaning an editor started by typing a definition over an
 * existing article is an update, not a create, and a warning kept to creates would never reach the
 * one screen it was written for. The two acts an update's descriptions are (D7) are asked about
 * with one exclusion: the senses this entry already links are not in the answer. That is what keeps
 * D7's shared edit silent — the definition of the sense being edited already lives in the database,
 * so asking plainly about it would answer with that very sense and tell the editor they might mean
 * what they are standing in — and what still answers the case worth answering: the description that
 * makes a new sense duplicates an old one, and the description that edits this entry's sense into
 * words another sense already states, which is the same duplicate arriving by another road.
 */
@Component
internal class SenseAlreadyExists(private val questions: KashubianEntryQuestions) {

    fun senseIdsAlreadyStating(draft: KashubianEntryDraft): List<Long> =
            askedAbout(draft, emptyList())

    /** The same ask for an update, which is why the entry's own senses are named here: they are
     *  the ones being edited, and D7 says editing one is what sharing it means. */
    fun senseIdsAlreadyStatingAt(entryId: Long, draft: KashubianEntryDraft): List<Long> =
            askedAbout(draft, questions.senseIdsLinkedByEntry(entryId))

    private fun askedAbout(draft: KashubianEntryDraft, notThese: List<Long>): List<Long> =
            draft.meanings.mapNotNull { it.sense }
                    .mapNotNull { it.definition.polishText() }
                    .flatMap { questions.senseIdsByDefinitionText(it) }
                    .filterNot { it in notThese }
                    .distinct()
                    .sorted()

    private fun LocalizedText?.polishText(): String? =
            this?.text(DictionaryTextLanguage.POLISH)?.takeIf { it.isNotBlank() }
}
