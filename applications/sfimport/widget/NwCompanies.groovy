import org.apache.ofbiz.entity.jdbc.SQLProcessor

def group = delegator.getEntityGroupName("NwCompany")
def processor = new SQLProcessor(delegator, delegator.getGroupHelperInfo(group))
try {
    def connection = processor.getConnection()
    connection.prepareStatement("SELECT * FROM nw_company_ofbiz LIMIT 100").withCloseable { statement ->
        statement.executeQuery().withCloseable { result ->
            def metadata = result.metaData
            context.companyFields = (1..metadata.columnCount).collect { metadata.getColumnLabel(it) }
            def rows = []
            while (result.next()) {
                rows.add((1..metadata.columnCount).collect { result.getObject(it)?.toString() ?: "" })
            }
            context.companies = rows
        }
    }
} finally {
    processor.close()
}
