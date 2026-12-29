package tk.aizydorczyk.kashubian.entry.out.graph.page

import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLPagedModel

data class KashubianEntriesPaged(val pages: Int,
    val total: Int,
    val select: List<KashubianEntryGraphQL>) {
    constructor(pagedModel: GraphQLPagedModel<KashubianEntryGraphQL>) :
            this(pagedModel.pages, pagedModel.total, pagedModel.select)
}
