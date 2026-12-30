package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Record
import org.jooq.Result
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLMapper

/**
 * A page of senses: each one assembled once, however many rows the query answered for it.
 *
 * The rows of a shared sense are its links' rows — an entry linking it is one more way to reach the
 * same node — so a page of ten senses may be hundreds of rows and still answer ten senses.
 */
internal class SenseGraphQLMapper : GraphQLMapper<SenseGraphQL> {
    override fun map(results: Result<Record>): List<SenseGraphQL> {
        val nodes = SenseNodes()

        for (record in results) {
            SenseReading.senseOf(record, nodes)
            SenseReading.read(record, nodes)
        }

        return nodes.senses.values.toList()
    }
}
