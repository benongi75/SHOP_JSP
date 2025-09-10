package shop.dao;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import shop.dto.Order;
import shop.dto.Product;

public class OrderRepository extends JDBConnection {
	
	/**
	 * 주문 등록
	 * @param user
	 * @return
	 */
	public int insert(Order order) {
		int orderNo = 0;
		String sql = "INSERT INTO `order` (ship_name, zip_code, country, address, `date`, order_pw, user_id, total_price, phone) "
				   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
		try {
			psmt = con.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS);
			psmt.setString(1, order.getShipName());
			psmt.setString(2, order.getZipCode());
			psmt.setString(3, order.getCountry());
			psmt.setString(4, order.getAddress());
			psmt.setString(5, order.getDate());
			psmt.setString(6, order.getOrderPw());
			psmt.setString(7, order.getUserId());
			psmt.setInt(8, order.getTotalPrice());
			psmt.setString(9, order.getPhone());
			int result = psmt.executeUpdate();
			if (result > 0) {
				rs = psmt.getGeneratedKeys();
				if (rs.next()) {
					orderNo = rs.getInt(1);
				}
				rs.close();
			}
		} catch (SQLException e) {
			System.err.println("주문 등록 중 에러: " + e.getMessage());
		}
		return orderNo;
	}

	/** 주문 등록 + 품목(출고) 처리 */
	public int insert(Order order, List<Product> items) {
		if (con == null) return 0; // 목업 모드 미지원
		int orderNo = 0;
		try {
			con.setAutoCommit(false);
			orderNo = insert(order);
			if (orderNo == 0) {
				con.rollback();
				return 0;
			}
			// 상품 출고 기록 및 재고 차감
			String ioSql = "INSERT INTO product_io (product_id, order_no, amount, type, user_id) VALUES (?,?,?,?,?)";
			String stockSql = "UPDATE product SET units_in_stock = units_in_stock - ? WHERE product_id = ?";
			for (Product p : items) {
				if (p.getQuantity() <= 0) continue;
				psmt = con.prepareStatement(ioSql);
				psmt.setString(1, p.getProductId());
				psmt.setInt(2, orderNo);
				psmt.setInt(3, p.getQuantity());
				psmt.setString(4, "OUT");
				psmt.setString(5, order.getUserId());
				psmt.executeUpdate();

				psmt = con.prepareStatement(stockSql);
				psmt.setInt(1, p.getQuantity());
				psmt.setString(2, p.getProductId());
				psmt.executeUpdate();
			}
			con.commit();
		} catch (SQLException e) {
			try { con.rollback(); } catch (SQLException ignore) {}
			System.err.println("주문 + 출고 처리 중 에러: " + e.getMessage());
			return 0;
		} finally {
			try { con.setAutoCommit(true); } catch (SQLException ignore) {}
		}
		return orderNo;
	}

	/**
	 * 최근 등록한 orderNo 
	 * @return
	 */
	public int lastOrderNo() {
		int last = 0;
		String sql = "SELECT IFNULL(MAX(order_no),0) AS last_no FROM `order`";
		try {
			psmt = con.prepareStatement(sql);
			rs = psmt.executeQuery();
			if (rs.next()) last = rs.getInt("last_no");
			rs.close();
		} catch (SQLException e) {
			System.err.println("최근 주문번호 조회 중 에러: " + e.getMessage());
		}
		return last;
	}

	
	/**
	 * 주문 내역 조회 - 회원
	 * @param userId
	 * @return
	 */
	public List<Product> list(String userId) {
		List<Product> list = new ArrayList<>();
		String sql =
			"SELECT o.order_no, p.product_id, p.name, p.unit_price, io.amount " +
			"FROM `order` o " +
			"JOIN product_io io ON o.order_no = io.order_no " +
			"JOIN product p ON io.product_id = p.product_id " +
			"WHERE o.user_id = ? " +
			"ORDER BY o.order_no DESC, p.product_id";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, userId);
			rs = psmt.executeQuery();
			while (rs.next()) {
				Product pr = new Product();
				pr.setOrderNo(rs.getInt("order_no"));
				pr.setProductId(rs.getString("product_id"));
				pr.setName(rs.getString("name"));
				pr.setUnitPrice(rs.getInt("unit_price"));
				pr.setQuantity(rs.getInt("amount"));
				list.add(pr);
			}
			rs.close();
		} catch (SQLException e) {
			System.err.println("회원 주문내역 조회 중 에러: " + e.getMessage());
		}
		return list;
	}
	
	/**
	 * 주문 내역 조회 - 비회원
	 * @param phone
	 * @param orderPw
	 * @return
	 */
	public List<Product> list(String phone, String orderPw) {
		List<Product> list = new ArrayList<>();
		String sql =
			"SELECT o.order_no, p.product_id, p.name, p.unit_price, io.amount " +
			"FROM `order` o " +
			"JOIN product_io io ON o.order_no = io.order_no " +
			"JOIN product p ON io.product_id = p.product_id " +
			"WHERE o.phone = ? AND o.order_pw = ? " +
			"ORDER BY o.order_no DESC, p.product_id";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, phone);
			psmt.setString(2, orderPw);
			rs = psmt.executeQuery();
			while (rs.next()) {
				Product pr = new Product();
				pr.setOrderNo(rs.getInt("order_no"));
				pr.setProductId(rs.getString("product_id"));
				pr.setName(rs.getString("name"));
				pr.setUnitPrice(rs.getInt("unit_price"));
				pr.setQuantity(rs.getInt("amount"));
				list.add(pr);
			}
			rs.close();
		} catch (SQLException e) {
			System.err.println("비회원 주문내역 조회 중 에러: " + e.getMessage());
		}
		return list;
	}
	
}






























