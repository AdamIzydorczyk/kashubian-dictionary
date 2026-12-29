package tk.aizydorczyk.kashubian.shared.graph

import org.jooq.QueryPart

data class FieldWithJoins(val field: QueryPart, val joins: List<JoinTableWithCondition>)