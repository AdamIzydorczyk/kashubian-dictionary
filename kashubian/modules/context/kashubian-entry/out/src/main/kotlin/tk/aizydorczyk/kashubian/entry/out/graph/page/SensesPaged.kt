package tk.aizydorczyk.kashubian.entry.out.graph.page

import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLPagedModel

data class SensesPaged(val pages: Int, val total: Int, val select: List<SenseGraphQL>) {
    constructor(pagedModel: GraphQLPagedModel<SenseGraphQL>) :
            this(pagedModel.pages, pagedModel.total, pagedModel.select)
}
