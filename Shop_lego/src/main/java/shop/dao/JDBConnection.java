package shop.dao;

import java.io.FileReader;
import java.io.Reader;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.Properties;

public class JDBConnection {
	
	public Connection con;				// 연결된 드라이버에 SQL을 요청할 객체를 생성하는 클래스
	public Statement stmt;				// SQL 실행 요청을 하는 클래스
	public PreparedStatement psmt;		// Statement 에서 ? 파라미터 확장기능을 추가로 제공하는 클래스
	public ResultSet rs;				// SQL 실행 결과를 받아오는 클래스
	
	// 기본 생성자
	public JDBConnection() {
		// Try to configure connection from classpath db.properties; if missing or failing,
		// leave 'con' as null so repositories can fall back to mock data.
		try {
			ClassLoader cl = JDBConnection.class.getClassLoader();
			java.net.URL res = cl.getResource("db.properties");
			if (res == null) {
				res = cl.getResource("shop/dao/db.properties");
			}
			if (res == null) {
				return; // operate without DB
			}
			Properties properties = new Properties();
			try (Reader reader = new FileReader(res.getPath())) {
				properties.load(reader);
			}
			String driver = properties.getProperty("driver");
			String url = properties.getProperty("url");
			String id = properties.getProperty("id");
			String pw = properties.getProperty("pw");
			if (driver != null && url != null) {
				Class.forName(driver);
				con = DriverManager.getConnection(url, id, pw);
			}
	} catch (java.io.IOException | ClassNotFoundException | java.sql.SQLException ignore) { /* stay in mock mode */ }
	}
	
//	public static void main(String[] args) {
//		JDBConnection jdbc = new JDBConnection();
//	}

}






