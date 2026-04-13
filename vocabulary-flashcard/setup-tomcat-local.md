# Chạy Dự Án Vocabulary Flashcard Trên External Tomcat

## Yêu cầu trước
- Tomcat đã cài tại: `C:\apache-tomcat-9.0.115`
- Database: MySQL với Database `springbootweb` (như cấu hình trong `application.properties`)
- Project đã được chuyển sang `packaging=war`

---

## Cách chạy nhanh (1 lệnh duy nhất - tự mở trình duyệt)

Dán lệnh này vào PowerShell:

```powershell
& "C:\apache-tomcat-9.0.115\bin\shutdown.bat"; Start-Sleep -Seconds 3; Remove-Item -Recurse -Force "C:\apache-tomcat-9.0.115\webapps\ROOT" -ErrorAction SilentlyContinue; Remove-Item -Force "C:\apache-tomcat-9.0.115\webapps\ROOT.war" -ErrorAction SilentlyContinue; $env:CATALINA_HOME = "C:\apache-tomcat-9.0.115"; cd "d:\vibe code\App English\vocabulary-flashcard"; mvn clean package -DskipTests; Copy-Item "target\vocabulary-flashcard-0.0.1-SNAPSHOT.war" "C:\apache-tomcat-9.0.115\webapps\ROOT.war" -Force; & "C:\apache-tomcat-9.0.115\bin\startup.bat"; Start-Sleep -Seconds 20; Start-Process "http://localhost:8080/"
```

> URL ứng dụng chạy tại:
> - Quản lý từ vựng: `http://localhost:8080/`
> - Học Flashcard: `http://localhost:8080/flashcards`

---

## Cách chạy Từng bước

### Bước 1: Dừng Tomcat & Xóa Cache Cũ

```powershell
& "C:\apache-tomcat-9.0.115\bin\shutdown.bat"
Start-Sleep -Seconds 3
Remove-Item -Recurse -Force "C:\apache-tomcat-9.0.115\webapps\ROOT" -ErrorAction SilentlyContinue
Remove-Item -Force "C:\apache-tomcat-9.0.115\webapps\ROOT.war" -ErrorAction SilentlyContinue
```

### Bước 2: Build WAR file

```powershell
$env:CATALINA_HOME = "C:\apache-tomcat-9.0.115"
cd "d:\vibe code\App English\vocabulary-flashcard"
mvn clean package -DskipTests
```

File WAR sẽ được tạo tại: `target/vocabulary-flashcard-0.0.1-SNAPSHOT.war`

### Bước 3: Deploy WAR vào Tomcat dưới tên ROOT.war

```powershell
Copy-Item "target\vocabulary-flashcard-0.0.1-SNAPSHOT.war" "C:\apache-tomcat-9.0.115\webapps\ROOT.war" -Force
```

### Bước 4: Khởi động Tomcat + mở trình duyệt

```powershell
& "C:\apache-tomcat-9.0.115\bin\startup.bat"
Start-Sleep -Seconds 20
Start-Process "http://localhost:8080/"
```

---

## Dừng Tomcat Mọi Lúc
```powershell
& "C:\apache-tomcat-9.0.115\bin\shutdown.bat"
```
