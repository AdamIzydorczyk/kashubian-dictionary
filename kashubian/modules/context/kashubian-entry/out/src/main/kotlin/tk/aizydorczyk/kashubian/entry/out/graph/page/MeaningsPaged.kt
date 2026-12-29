package tk.aizydorczyk.kashubian.entry.out.graph.page

import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLPagedModel

data class MeaningsPaged(val pages: Int, val total: Int, val select: List<MeaningGraphQL>) {
    constructor(pagedModel: GraphQLPagedModel<MeaningGraphQL>) :
            this(pagedModel.pages, pagedModel.total, pagedModel.select)
}
