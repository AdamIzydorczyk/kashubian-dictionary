package tk.aizydorczyk.kashubian.entry.out.events

import com.fasterxml.jackson.annotation.JsonProperty
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The version of the event payloads this build records (D2 of EVENT_LOG_PLAN.md). A payload is
 * a snapshot of the command shapes it was recorded from, so a log written by another version of
 * them is not readable here: the replay accepts only the version this build writes.
 *
 * Version 1 is the log as created by `V1_0_5__event.sql` — no version column, and a
 * `CREATE_ENTRY` payload without the ids the write produced. Version 2 records those ids,
 * which is what lets a replay reproduce them instead of hoping the sequences line up.
 * Version 3 is the localized text: a payload's notes and definitions are no longer strings but
 * objects of the four languages (`LocalizedTextDto`), so a version 2 payload would either fail
 * to read or invent a Polish slot out of an untyped string. Version 4 is the homograph sense
 * number (`CreateEntryEvent.homographNumber`, D5 of HOMOGRAPH_PLAN.md): recovery restores a
 * create under the number that write was assigned, because re-deriving it would restore the
 * renumbered groups of the P1 migration in the wrong order — those numbers came from the
 * migration, not from the log). Version 5 is the sense: a payload's meanings are *links* now (a
 * position, and either the id of an existing sense or the content of a new one) and a translation
 * is a row per target word, so a version 4 payload describes a meaning that is a sense and a link
 * at once, and a translation carrying four languages in one object — neither reads here, and
 * neither could be mapped without deciding what a sense is on the reader's behalf. Version 5 also
 * records the sense ids a create's links point at, for the reason it already records the entry and
 * meaning ids: a replay restores the senses that write made under those ids instead of handing one
 * definition a new identity per entry that shares it. The 81 948 version-1 rows production held
 * were dumped and truncated at the deploy that began recording v5 (D10 of SENSE_PLAN.md): no
 * mapping from v1 exists — those payloads predate meanings owning their own definitions, let alone
 * senses. Old logs stay on disk; the replay says so loudly, and the data comes from a reseed or a
 * migrated copy of production.
 *
 * Version 6 is the row-level operation: one target word written on, or taken off, one sense
 * (`AddSenseTranslationEvent`, `RemoveSenseTranslationEvent`). It exists because an answer to "what
 * English word stands for this gloss of this sense" *is* a row, not an article: PUTting an article
 * to add one word puts that article's paradigms, examples and notes at the mercy of whatever the
 * sender failed to carry back — measured on one 39-row translation batch, 115 entries, 639 word
 * forms and 332 examples re-sent to say 39 words. The entry payloads are unchanged: a create and an
 * update still carry the whole entry, and one log holds both kinds, which is what the dictionary's
 * editor and its translation pipeline write against the same database. A v5 log has no such rows to
 * read, and the new event types are what a v5 replay would stop on, so the version moves with them;
 * the rows of the previous contract are archived and the log continues (D10's recipe, repeated).
 */
const val EVENT_CONTRACT_VERSION: Int = 6

/**
 * An operation on the kashubian-entry aggregate, as the event log records it. The REST adapter
 * publishes it inside the transaction of the write, the event sink appends it.
 */
interface KashubianEntryApplicationEvent {
    /**
     * The audit of the operation — never part of the payload. The log keeps it in the row's own
     * `invoked_by`/`invoked_at` columns, which is where recovery reads it from, so writing it
     * into the payload as well only duplicated it (R9 of EVENT_LOG_PLAN.md): the property is
     * write-only for Jackson — read when a replay hands the recorded audit back in, never
     * written out. A plan deviation worth naming: a plain `@JsonIgnore` cannot work here, a
     * property its own class requires in its constructor cannot be missing on read either.
     */
    @get:JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    val auditingInformation: AuditingInformation
    fun eventType(): String

    /** The contract version of this payload; the sink stamps it into the log. It is the
     *  version of this module's shapes, so no event class states it separately. */
    fun eventVersion(): Int = EVENT_CONTRACT_VERSION
}
