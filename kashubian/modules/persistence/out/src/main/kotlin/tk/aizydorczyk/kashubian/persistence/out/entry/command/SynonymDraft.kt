package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * A synonym edge of the sense being written (D8). 'synonym' is the *target* sense's id, and an id
 * appears here because the payload names another existing item — that is how this project states
 * an assignment (OtherDraft.other names an entry, a hypernym names a sense): a target is found by
 * search, never retyped (D11). The owning sense is not named; the store knows which sense it is
 * writing under. See ProverbDraft.
 */
data class SynonymDraft(
        val synonym: Long,
        val note: LocalizedText?
)
