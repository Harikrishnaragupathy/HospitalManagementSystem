package Billing;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet implementation class BillingClass
 */
@WebServlet("/BillingClass")
public class BillingClass extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 * @see HttpServlet#HttpServlet()
	 */
	public BillingClass() {
		super();
		// TODO Auto-generated constructor stub
	}

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		// TODO Auto-generated method stub
		String patientIdStr = request.getParameter("patientId");
		String doctorIdStr = request.getParameter("doctorId");
		String consultationStr = request.getParameter("consultation");
		String roomStr = request.getParameter("room");
		String labStr = request.getParameter("lab");
		String dressingStr = request.getParameter("dressing");
		String billDate = request.getParameter("billDate");
		String gstPercentStr = request.getParameter("gstPercent");
		String type = request.getParameter("concessionType");
		double value = Double.parseDouble(request.getParameter("concessionValue"));
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		// TODO Auto-generated method stub
		doGet(request, response);
	}

}
