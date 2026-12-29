package tk.aizydorczyk.kashubian.shared.graph

data class GraphQLPagedModel<out GraphQLModel>(val pages: Int, val total: Int, val select: List<GraphQLModel>)
