<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ include file="DBConnection.jsp"%>

<%
String username = (String) session.getAttribute("username");
String Pat="";
String Doc="";
String Appo="";
String Rep="";
String Bills="";
String RoleID="";
String HospName="";
// ================= Login INFO =================
PreparedStatement ps6 = con.prepareStatement(
"SELECT PATIENTS, DOCTORS, APPOINMENTS, BILLING, REPORTS, ROLE_DET FROM LOGINDETAILS WHERE USER_DET = ?"
);

ps6.setString(1, username);

ResultSet rs6 = ps6.executeQuery();

if(rs6.next()){
    Pat = rs6.getString("PATIENTS");
    Doc = rs6.getString("DOCTORS");
    Appo = rs6.getString("APPOINMENTS");
    Rep = rs6.getString("REPORTS");
    Bills = rs6.getString("BILLING");
    RoleID=rs6.getString("ROLE_DET");
}

rs6.close();
ps6.close();
//================= HOSPITAL INFO =================
Statement st5 = con.createStatement();
ResultSet rs5 = st5.executeQuery("SELECT HOSP_NAME FROM info");

if(rs5.next()){
    HospName = rs5.getString("HOSP_NAME");
}
rs5.close();
st5.close();
PreparedStatement ps = null;
ResultSet rs = null;

String billNo = "";
int nextNumber = 1;

try {

	// Generate Next Bill Number
	ps = con.prepareStatement("SELECT COUNT(*) FROM BILLING");
	rs = ps.executeQuery();
	if (rs.next()) {
		nextNumber = rs.getInt(1) + 1;
	}
	billNo = String.format("INV%03d", nextNumber);

} catch (Exception e) {
	e.printStackTrace();
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Hospital Billing</title>
<link rel="stylesheet" href="biilingJSP.css">
</head>
<body>

	<div class="container">

		<!-- Sidebar -->
		<aside class="sidebar">
			<h1 class="logo">🏥 HMS</h1>
      <ul>
<li onclick="location.href='Main.jsp'">Dashboard</li>

<% if("1".equals(Pat)) { %>
<li onclick="location.href='patients.jsp'" >Patients</li>
<% } %>

<% if("1".equals(Doc)) { %>
<li onclick="location.href='Doctor.jsp'">Doctors</li>
<% } %>

<% if("1".equals(Appo)) { %>
<li onclick="location.href='Appoinments.jsp'">Appointments</li>
<% } %>

<% if("1".equals(Bills)) { %>
<li class="active">Billing</li>
<% } %>

<% if("1".equals(Rep)) { %>
<li onclick="location.href='Reports.jsp'">Reports</li>
<% } %>

<% if("1".equals(RoleID)) { %>
<li onclick="location.href='LoginCrud.jsp'">User Control</li>
<% } %>

<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>

</ul>
		</aside>

		<!-- Main Content -->
		<main class="main-content">

			<form method="post">

				<!-- Header -->
				<header class="billing-header">
					<h1>Hospital Billing</h1>
					<p id="welcomeText"></p>
				</header>

				<!-- Patient Details -->
				<section class="card">
					<h2>Patient Details</h2>
					<div class="grid">

						<!-- Patient Dropdown -->
						<select name="patientId" required>
							<option>Select Patient</option>
							<%
							try {
								ps = con.prepareStatement("SELECT ID, NAME FROM PATIENTDETAILS");
								rs = ps.executeQuery();
								while (rs.next()) {
							%>
							<option value="<%=rs.getInt("ID")%>">
								<%=rs.getString("NAME")%>
							</option>
							<%
							}
							} catch (Exception e) {
							e.printStackTrace();
							}
							%>
						</select>

						<!-- Doctor Dropdown -->
						<select name="doctorId" required>
							<option>Select Doctor</option>
							<%
							try {
								ps = con.prepareStatement("SELECT ID, DOCTOR_NAME FROM DOCTORDETAILS");
								rs = ps.executeQuery();
								while (rs.next()) {
							%>
							<option value="<%=rs.getInt("ID")%>">
								<%=rs.getString("DOCTOR_NAME")%>
							</option>
							<%
							}
							} catch (Exception e) {
							e.printStackTrace();
							}
							%>
						</select>

						<!-- Date -->
						<input type="date" name="billDate" required>

					</div>
				</section>

				<!-- Charges -->
				<section class="card">
					<h2>Charges and Fees</h2>

					<table>
						<tr>
							<th>Description</th>
							<th>Amount (₹)</th>
						</tr>

						<tr>
							<td>Doctor Consultation</td>
							<td><input type="number" name="consultation"
								id="consultation" oninput="calculateTotal()" placeholder="₹">
							</td>
						</tr>

						<tr>
							<td>Room Charges</td>
							<td><input type="number" name="room" id="room"
								oninput="calculateTotal()" placeholder="₹"></td>
						</tr>

						<tr>
							<td>Lab Tests</td>
							<td><input type="number" name="lab" id="lab"
								oninput="calculateTotal()" placeholder="₹"></td>
						</tr>

						<tr>
							<td><input type="checkbox" id="dressingCheck"
								onchange="toggleDressing()"> Dressing Charges</td>
							<td><input type="number" name="dressing" id="dressing"
								oninput="calculateTotal()" placeholder="₹"
								style="display: none;"></td>
						</tr>

					</table>

					<!-- GST Dropdown -->
					<div style="margin-top: 15px;">
						<label>Select GST:</label> <select name="gstPercent" id="gst"
							onchange="calculateTotal()">
							<option value="0">0%</option>
							<option value="5">5%</option>
							<option value="12">12%</option>
							<option value="18">18%</option>
						</select>
					</div>

					<!-- Concession Section -->
					<div style="margin-top: 15px;">
						<input type="checkbox" id="concessionCheck"
							onchange="toggleConcession()"> <label>Apply
							Concession</label>

						<div id="concessionBox" style="display: none; margin-top: 10px;">
							<select name="concessionType" id="concessionType"
								onchange="calculateTotal()">
								<option value="percent">Percentage (%)</option>
								<option value="amount">Amount (₹)</option>
							</select> <input type="number" id="concessionValue" name="concessionAmt"
								placeholder="Enter Concession" oninput="calculateTotal()">
						</div>
					</div>
				</section>

				<br>

				<section class="card invoice" id="invoiceArea">

					<div class="invoice-header">
						<div>
							<h2>🏥 <%= HospName %></h2>
							<p>Salem, Tamil Nadu</p>
							<p>Phone: 9876543210</p>
						</div>

						<div class="invoice-info">
							<p>
								<strong>Invoice No:</strong>
								<%=billNo%></p>
							<p>
								<strong>Date:</strong> <span id="invoiceDate"></span>
							</p>
						</div>
					</div>

					<hr>

					<h3 class="invoice-title">Bill Details</h3>

					<table class="invoice-table" id="billTable">
						<thead>
							<tr>
								<th>Description</th>
								<th style="text-align: right;">Amount (₹)</th>
							</tr>
						</thead>
						<tbody id="billBody"></tbody>
					</table>



					<div class="totals-section">
						<div class="total-row">
							<span>Subtotal</span> <span id="subtotal">₹ 0.00</span>
						</div>

						<div class="total-row">
							<span>GST</span> <span id="tax">₹ 0.00</span>
						</div>

						<div class="total-row">
							<span>Discount</span> <span id="discount">₹ 0.00</span>
						</div>

						<div class="grand-total">
							<span>TOTAL AMOUNT</span> <span id="total">₹ 0.00</span>
						</div>
					</div>

					<div class="invoice-footer">
						<p>Authorized Signature</p>
						<br> <br>
						<p>_______________________</p>
					</div>

				</section>

				<div class="print-btn-wrapper">
					<button class="btn" type="submit" name="saveBill">
						Generate & Print Invoice</button>
				</div>

			</form>

		</main>
	</div>

	<script>
		/* Toggle Dressing */
		function toggleDressing() {
			const check = document.getElementById("dressingCheck");
			const dressingInput = document.getElementById("dressing");

			if (check.checked) {
				dressingInput.style.display = "block";
			} else {
				dressingInput.style.display = "none";
				dressingInput.value = "";
			}
			calculateTotal();
		}

		/* Toggle Concession */
		function toggleConcession() {
			const box = document.getElementById("concessionBox");
			box.style.display = document.getElementById("concessionCheck").checked ? "block"
					: "none";
			calculateTotal();
		}

		function calculateTotal() {

			let consultation = parseFloat(document
					.getElementById("consultation").value) || 0;
			let room = parseFloat(document.getElementById("room").value) || 0;
			let lab = parseFloat(document.getElementById("lab").value) || 0;

			let dressing = 0;
			if (document.getElementById("dressingCheck").checked) {
				dressing = parseFloat(document.getElementById("dressing").value) || 0;
			}

			let billBody = document.getElementById("billBody");
			billBody.innerHTML = "";

			function addRow(name, amount) {
				if (amount > 0) {
					let row = document.createElement("tr");

					let col1 = document.createElement("td");
					col1.innerText = name;

					let col2 = document.createElement("td");
					col2.style.textAlign = "right";
					col2.innerText = "₹ " + amount.toFixed(2);

					row.appendChild(col1);
					row.appendChild(col2);

					billBody.appendChild(row);
				}
			}

			/* Add rows properly */
			addRow("Doctor Consultation", consultation);
			addRow("Room Charges", room);
			addRow("Lab Tests", lab);
			addRow("Dressing Charges", dressing);

			/* Subtotal */
			let subtotal = consultation + room + lab + dressing;

			/* GST */
			let gstPercent = parseFloat(document.getElementById("gst").value) || 0;
			let tax = (subtotal * gstPercent) / 100;
			let amountAfterTax = subtotal + tax;

			/* Discount */
			let discount = 0;

			if (document.getElementById("concessionCheck").checked) {
				let type = document.getElementById("concessionType").value;
				let value = parseFloat(document
						.getElementById("concessionValue").value) || 0;

				if (type === "percent") {
					discount = (amountAfterTax * value) / 100;
				} else {
					discount = value;
				}
			}

			let finalTotal = amountAfterTax - discount;

			document.getElementById("subtotal").innerText = "₹ "
					+ subtotal.toFixed(2);
			document.getElementById("tax").innerText = "₹ " + tax.toFixed(2);
			document.getElementById("discount").innerText = "₹ "
					+ discount.toFixed(2);
			document.getElementById("total").innerText = "₹ "
					+ finalTotal.toFixed(2);
		}

		/* Auto set invoice date */
		function setInvoiceDate() {
			document.getElementById("invoiceDate").innerText = new Date()
					.toLocaleDateString();
		}

		/* Run on page load */
		window.onload = function() {
			setInvoiceDate();
			calculateTotal();
		}
	</script>

</body>
</html>

<%
if (request.getParameter("saveBill") != null) {
	try {

		String patientId = request.getParameter("patientId");
		String doctorId = request.getParameter("doctorId");

		double consultation = request.getParameter("consultation") != null
		&& !request.getParameter("consultation").isEmpty()
				? Double.parseDouble(request.getParameter("consultation"))
				: 0;

		double room = request.getParameter("room") != null && !request.getParameter("room").isEmpty()
		? Double.parseDouble(request.getParameter("room"))
		: 0;

		double lab = request.getParameter("lab") != null && !request.getParameter("lab").isEmpty()
		? Double.parseDouble(request.getParameter("lab"))
		: 0;

		double dressing = request.getParameter("dressing") != null && !request.getParameter("dressing").isEmpty()
		? Double.parseDouble(request.getParameter("dressing"))
		: 0;

		String billDate = request.getParameter("billDate");

		double gstPercent = Double.parseDouble(request.getParameter("gstPercent"));

		/* ================= CALCULATION ================= */

		double subtotal = consultation + room + lab + dressing;

		double gstAmount = (subtotal * gstPercent) / 100;

		double amountAfterTax = subtotal + gstAmount;

		/* ========== CONCESSION HANDLING ========== */

		double concessionPerc = 0;
		double concessionAmt = 0;
		double discount = 0;
		String type = request.getParameter("concessionType");
		String valueStr = request.getParameter("concessionAmt");

		if (type != null && valueStr != null && !valueStr.trim().isEmpty()) {

	double value = Double.parseDouble(valueStr);

	if ("percent".equals(type)) {
		concessionPerc = value;
		discount = (amountAfterTax * value) / 100;
	} else {
		concessionAmt = value;
		discount = value;
	}
		}

		double finalTotal = amountAfterTax - discount;

		/* ================= INSERT QUERY (16 0Columns) ================= */
		String sql = "INSERT INTO BILLING (" + "PTNAME, DRNAME, DOCTOR_CONSULTATION, ROOM_CHARGES, LAB_TESTS, "
		+ "DRESSING_CHARGES, TS, DATE_BILLS, SUBTOTAL, GST_PERCENTAGE, "
		+ "GST_AMOUNT, TOTAL_AMOUNT, CONCESSION_PERC, CONCESSION_AMT, STATUS"
		+ ") VALUES (?,?,?,?,?, ?, CURRENT_TIMESTAMP, ?,?,?,?,?,?,?,?)";
		ps = con.prepareStatement(sql);
		ps.setString(1, patientId);
		ps.setString(2, doctorId);
		ps.setDouble(3, consultation);
		ps.setDouble(4, room);
		ps.setDouble(5, lab);
		ps.setDouble(6, dressing);
		java.sql.Date sqlDate = java.sql.Date.valueOf(billDate);
		ps.setDate(7, sqlDate);
		ps.setDouble(8, subtotal);
		ps.setDouble(9, gstPercent);
		ps.setDouble(10, gstAmount);
		ps.setDouble(11, finalTotal);
		ps.setDouble(12, concessionPerc);
		ps.setDouble(13, concessionAmt);
		ps.setInt(14, 0); // STATUS

		ps.executeUpdate();

		/* Get Last Inserted ID */
		PreparedStatement ps2 = con.prepareStatement("SELECT MAX(BILL_ID) FROM BILLING");
		ResultSet rs2 = ps2.executeQuery();

		int billId = 0;
		if (rs2.next()) {
	billId = rs2.getInt(1);
		}

		response.sendRedirect("PrintBill.jsp?id=" + billId);

	} catch (Exception e) {
		e.printStackTrace();
	}

}
%>
