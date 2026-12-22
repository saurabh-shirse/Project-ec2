set -e
cd ~/Student-Registration/backend

systemctl start mariadb
mariadb <<SQL
CREATE DATABASE IF NOT EXISTS student_db;
CREATE USER IF NOT EXISTS 'appuser'@'localhost' IDENTIFIED BY 'StrongPass123';
ALTER USER 'appuser'@'localhost' IDENTIFIED BY 'StrongPass123';
GRANT ALL PRIVILEGES ON student_db.* TO 'appuser'@'localhost';
SQL

P=src/main/resources/application.properties
mkdir -p src/main/resources
touch $P
cp $P ~/application.properties.bak
cp pom.xml ~/pom.xml.bak

sed -i '/^spring\.datasource\./d; /[Dd]ialect/d; /database-platform/d; /ddl-auto/d' $P
cat >> $P <<PROP

spring.datasource.url=jdbc:mariadb://localhost:3306/student_db
spring.datasource.username=appuser
spring.datasource.password=StrongPass123
spring.datasource.driver-class-name=org.mariadb.jdbc.Driver
spring.jpa.hibernate.ddl-auto=update
PROP

grep -q mariadb-java-client pom.xml || sed -i '0,/<dependencies>/s//<dependencies>\n<dependency><groupId>org.mariadb.jdbc<\/groupId><artifactId>mariadb-java-client<\/artifactId><scope>runtime<\/scope><\/dependency>/' pom.xml

command -v mvn >/dev/null || apt install -y maven
mvn clean package -DskipTests
java -jar target/*.jar
