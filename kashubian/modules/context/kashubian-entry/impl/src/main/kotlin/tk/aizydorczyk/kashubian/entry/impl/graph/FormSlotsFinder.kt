package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.DSLContext
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormSlotGraphQL
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.APPLICABLE_FORM_SLOT

/**
 * The inflection vocabulary: the slots a part of speech has, what each is called and where it stands
 * — `applicable_form_slot`, the view over the rows `scripts/generate-form-slots.sh` generated from
 * the model classes (VARIATION_PLAN.md D3).
 *
 * Not built on `AllFinderBase`, deliberately. That machinery pages, counts and orders by an id, and
 * these rows have none: a slot is addressed by its name (D3). Nor does it page: the vocabulary of one
 * sub type is what a form needs — all of it, complete, and the same list every time.
 *
 * It is asked per part of speech rather than as a field of an entry because that is what it is: a
 * property of the part of speech. Joined to entries it multiplies with their forms — measured on the
 * production corpus, 322 forms × 391 slots for one verb entry, 15 s to answer one entry that both
 * finders here answer in a fraction of a second (§4, P3's gate).
 */
@Component
internal class FormSlotsFinder(private val dsl: DSLContext) {

    /**
     * Every slot of `subType`, or of all of them when it is null. Ordered by the slot path, which
     * puts every group before the slots it groups and keeps the siblings of a group together; the
     * client orders those siblings by `ordering`, which is the order the paradigm asks for them in.
     */
    fun findFormSlots(subType: String?): List<WordFormSlotGraphQL> =
        dsl.select(APPLICABLE_FORM_SLOT.SLOT,
                APPLICABLE_FORM_SLOT.LABEL_KEY,
                APPLICABLE_FORM_SLOT.RENDER_KIND,
                APPLICABLE_FORM_SLOT.ORDERING)
                .from(APPLICABLE_FORM_SLOT)
                .apply { subType?.let { where(APPLICABLE_FORM_SLOT.SUB_TYPE.eq(it)) } }
                .orderBy(APPLICABLE_FORM_SLOT.SUB_TYPE.asc(), APPLICABLE_FORM_SLOT.SLOT.asc())
                .fetch()
                .map {
                    WordFormSlotGraphQL(
                            slot = it.get(APPLICABLE_FORM_SLOT.SLOT),
                            labelKey = it.get(APPLICABLE_FORM_SLOT.LABEL_KEY),
                            renderKind = it.get(APPLICABLE_FORM_SLOT.RENDER_KIND),
                            ordering = it.get(APPLICABLE_FORM_SLOT.ORDERING)?.toInt())
                }
}
