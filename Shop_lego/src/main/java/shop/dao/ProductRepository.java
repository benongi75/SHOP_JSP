package shop.dao;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import shop.dto.Product;

public class ProductRepository extends JDBConnection {
	
	/**
	 * 상품 목록
	 * @return
	 */
	public List<Product> list() {
		// DB 연결이 안되면 목업 데이터 반환
		if (con == null) {
			return getMockProducts();
		}

		List<Product> list = new ArrayList<>();
		String sql = "SELECT * FROM product ORDER BY product_id";
		try {
			psmt = con.prepareStatement(sql);
			rs = psmt.executeQuery();
			while (rs.next()) {
				list.add(mapRow(rs));
			}
			rs.close();
		} catch (SQLException e) {
			System.err.println("상품 목록 조회 중 에러. 목업 데이터로 대체합니다. " + e.getMessage());
			return getMockProducts();
		}
		return list;
	}
	
	
	/**
	 * 상품 목록 검색
	 * @param keyword
	 * @return
	 */
	public List<Product> list(String keyword) {
		if (keyword == null || keyword.trim().isEmpty()) {
			return list();
		}
		if (con == null) {
			// 목업에서 간단 검색
			String q = keyword.toLowerCase();
			List<Product> filtered = new ArrayList<>();
			for (Product p : getMockProducts()) {
				if ((p.getName() != null && p.getName().toLowerCase().contains(q))
					|| (p.getDescription() != null && p.getDescription().toLowerCase().contains(q))
					|| (p.getCategory() != null && p.getCategory().toLowerCase().contains(q))) {
					filtered.add(p);
				}
			}
			return filtered;
		}

		List<Product> list = new ArrayList<>();
		String sql = "SELECT * FROM product WHERE name LIKE ? OR description LIKE ? OR category LIKE ? ORDER BY product_id";
		try {
			psmt = con.prepareStatement(sql);
			String like = "%" + keyword + "%";
			psmt.setString(1, like);
			psmt.setString(2, like);
			psmt.setString(3, like);
			rs = psmt.executeQuery();
			while (rs.next()) {
				list.add(mapRow(rs));
			}
			rs.close();
		} catch (SQLException e) {
			System.err.println("상품 검색 중 에러. 목업 데이터로 대체합니다. " + e.getMessage());
			return list();
		}
		return list;
	}
	
	/**
	 * 상품 조회
	 * @param productId
	 * @return
	 */
	public Product getProductById(String productId) {
		if (productId == null || productId.isEmpty()) return null;
		if (con == null) {
			for (Product p : getMockProducts()) {
				if (productId.equals(p.getProductId())) return p;
			}
			return null;
		}

		Product product = null;
		String sql = "SELECT * FROM product WHERE product_id = ?";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, productId);
			rs = psmt.executeQuery();
			if (rs.next()) {
				product = mapRow(rs);
			}
			rs.close();
		} catch (SQLException e) {
			System.err.println("상품 조회 중 에러. 목업 데이터에서 조회합니다. " + e.getMessage());
			for (Product p : getMockProducts()) {
				if (productId.equals(p.getProductId())) return p;
			}
		}
		return product;
	}
	
	
	/**
	 * 상품 등록
	 * @param product
	 * @return
	 */
	public int insert(Product product) {
		if (con == null) return 0; // 목업 모드에서는 미지원
		int result = 0;
		String sql = "INSERT INTO product (product_id, name, unit_price, description, manufacturer, category, units_in_stock, `condition`, file, quantity) VALUES (?,?,?,?,?,?,?,?,?,?)";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, product.getProductId());
			psmt.setString(2, product.getName());
			if (product.getUnitPrice() == null) psmt.setNull(3, java.sql.Types.INTEGER); else psmt.setInt(3, product.getUnitPrice());
			psmt.setString(4, product.getDescription());
			psmt.setString(5, product.getManufacturer());
			psmt.setString(6, product.getCategory());
			psmt.setLong(7, product.getUnitsInStock());
			psmt.setString(8, product.getCondition());
			psmt.setString(9, product.getFile());
			psmt.setInt(10, product.getQuantity());
			result = psmt.executeUpdate();
		} catch (SQLException e) {
			System.err.println("상품 등록 중 에러: " + e.getMessage());
		}
		return result;
	}
	
	
	/**
	 * 상품 수정
	 * @param product
	 * @return
	 */
	public int update(Product product) {
		if (con == null) return 0; // 목업 모드에서는 미지원
		int result = 0;
		String sql = "UPDATE product SET name=?, unit_price=?, description=?, manufacturer=?, category=?, units_in_stock=?, `condition`=?, file=?, quantity=? WHERE product_id=?";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, product.getName());
			if (product.getUnitPrice() == null) psmt.setNull(2, java.sql.Types.INTEGER); else psmt.setInt(2, product.getUnitPrice());
			psmt.setString(3, product.getDescription());
			psmt.setString(4, product.getManufacturer());
			psmt.setString(5, product.getCategory());
			psmt.setLong(6, product.getUnitsInStock());
			psmt.setString(7, product.getCondition());
			psmt.setString(8, product.getFile());
			psmt.setInt(9, product.getQuantity());
			psmt.setString(10, product.getProductId());
			result = psmt.executeUpdate();
		} catch (SQLException e) {
			System.err.println("상품 수정 중 에러: " + e.getMessage());
		}
		return result;
	}
	
	
	
	/**
	 * 상품 삭제
	 * @param product
	 * @return
	 */
	public int delete(String productId) {
		if (con == null) return 0; // 목업 모드에서는 미지원
		int result = 0;
		String sql = "DELETE FROM product WHERE product_id = ?";
		try {
			psmt = con.prepareStatement(sql);
			psmt.setString(1, productId);
			result = psmt.executeUpdate();
		} catch (SQLException e) {
			System.err.println("상품 삭제 중 에러: " + e.getMessage());
		}
		return result;
	}

	// 공통 매핑
	private Product mapRow(java.sql.ResultSet rs) throws SQLException {
		Product p = new Product();
		p.setProductId(rs.getString("product_id"));
		p.setName(rs.getString("name"));
		int price = rs.getInt("unit_price");
		if (!rs.wasNull()) p.setUnitPrice(price); else p.setUnitPrice(null);
		p.setDescription(rs.getString("description"));
		p.setManufacturer(rs.getString("manufacturer"));
		p.setCategory(rs.getString("category"));
		p.setUnitsInStock(rs.getLong("units_in_stock"));
		p.setCondition(rs.getString("condition"));
		p.setFile(rs.getString("file"));
		p.setQuantity(rs.getInt("quantity"));
		return p;
	}

	// LEGO 목업 데이터
	private List<Product> getMockProducts() {
		List<Product> list = new ArrayList<>();
		list.add(mock("L100001", "LEGO Classic", 39900, "레고 클래식 베이직 세트", "LEGO", "Classic", 120, "NEW", "/static/img/legoimg/classic.png"));
		list.add(mock("L100002", "LEGO Batman Mobile 01", 89900, "배트맨 텀블러", "LEGO", "DC", 50, "NEW", "/static/img/legoimg/batmanmobile01.png"));
		list.add(mock("L100003", "LEGO Batman Mobile 02", 109900, "배트맨 배트모빌", "LEGO", "DC", 35, "HOT", "/static/img/legoimg/batmanmobile02.png"));
		list.add(mock("L100004", "LEGO Batman Mobile 03", 129900, "배트맨 배트포드", "LEGO", "DC", 20, "HOT", "/static/img/legoimg/batmanmobile03.png"));
		list.add(mock("L100005", "LEGO Arkham Asylum", 259900, "아캄 수용소", "LEGO", "DC", 10, "BEST", "/static/img/legoimg/batmanarkhamasylum.png"));
		list.add(mock("L100006", "LEGO Animal Crossing", 74900, "동물의 숲 마을", "LEGO", "Theme", 80, "NEW", "/static/img/legoimg/animalcrossing.png"));
		return list;
	}

	private Product mock(String id, String name, int price, String desc, String manufacturer, String category, long stock, String condition, String file) {
		Product p = new Product();
		p.setProductId(id);
		p.setName(name);
		p.setUnitPrice(price);
		p.setDescription(desc);
		p.setManufacturer(manufacturer);
		p.setCategory(category);
		p.setUnitsInStock(stock);
		p.setCondition(condition);
		p.setFile(file);
		p.setQuantity(0);
		return p;
	}
}





























