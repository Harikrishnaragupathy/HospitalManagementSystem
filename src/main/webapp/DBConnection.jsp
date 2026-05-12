<%@ page import="java.sql.*"%>
<%
Connection con = null;
try {
	Class.forName("oracle.jdbc.driver.OracleDriver");
	con = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "TEST_DATA", "hkr");
} catch (Exception e) {
	out.println("DB Connection Failed: " + e.getMessage());
}
%>
