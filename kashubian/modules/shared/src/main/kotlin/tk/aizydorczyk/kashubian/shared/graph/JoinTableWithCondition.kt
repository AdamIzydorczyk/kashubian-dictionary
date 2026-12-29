package tk.aizydorczyk.kashubian.shared.graph

import org.jooq.Condition
import org.jooq.impl.TableImpl

data class JoinTableWithCondition(val joinTable: TableImpl<*>, val joinCondition: Condition)