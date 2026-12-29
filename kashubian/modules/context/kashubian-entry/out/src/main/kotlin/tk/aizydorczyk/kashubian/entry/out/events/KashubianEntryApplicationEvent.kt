package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

interface KashubianEntryApplicationEvent {
    val auditingInformation: AuditingInformation
    fun eventType(): String
}