package tk.aizydorczyk.kashubian.persistence.impl.entry.query

import tools.jackson.databind.ObjectMapper
import org.springframework.jdbc.datasource.DataSourceUtils
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.store.WordOfTheDayStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.WordOfTheDayRecord
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText
import javax.sql.DataSource

/** The day's words via the schema's `find_word_of_the_day` function. */
@Repository
@Transactional(propagation = SUPPORTS)
internal class WordOfTheDayStoreImpl(private val dataSource: DataSource,
    private val objectMapper: ObjectMapper) : WordOfTheDayStore {

    override fun findRandomWordOfTheDay(seed: Double): List<WordOfTheDayRecord> =
            // The SQL function returns a refcursor; it lives only in the current transaction,
            // so this must run on the transaction's own connection (DataSourceUtils), not a
            // fresh one. pgjdbc then hands the cursor back as a java.sql.ResultSet object in
            // the single column of `select * from fn()`.
            transactionalConnection { connection ->
                connection.prepareStatement("select * from find_word_of_the_day(?)").use { statement ->
                    statement.setDouble(1, seed)
                    statement.executeQuery().use { outer ->
                        if (!outer.next()) return@transactionalConnection emptyList()
                        (outer.getObject(1) as? java.sql.ResultSet)?.use { cursor ->
                            buildList {
                                while (cursor.next()) {
                                    add(WordOfTheDayRecord(
                                            entryId = cursor.getLong("id"),
                                            word = cursor.getString("word"),
                                            homographNumber = cursor.getInt("homograph_number"),
                                            homographTotal = cursor.getInt("homograph_total"),
                                            // `find_word_of_the_day` answers the definition as the
                                            // jsonb of its languages — the same json `LocalizedText`
                                            // is named by
                                            position = cursor.getInt("position"),
                                            definition = objectMapper
                                                    .readValue(cursor.getString("definition"),
                                                            LocalizedText::class.java)))
                                }
                            }
                        } ?: emptyList()
                    }
                }
            }

    private fun <T> transactionalConnection(block: (java.sql.Connection) -> T): T {
        val connection = DataSourceUtils.getConnection(dataSource)
        try {
            return block(connection)
        } finally {
            DataSourceUtils.releaseConnection(connection, dataSource)
        }
    }
}
