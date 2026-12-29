package tk.aizydorczyk.kashubian.shared

import java.time.LocalDateTime

data class AuditingInformation(val userName: String, val executionTime: LocalDateTime)