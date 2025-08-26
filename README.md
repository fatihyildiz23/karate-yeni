# Karate Test Automation Framework

Bu proje, Karate framework kullanarak API testleri ve veritabanı entegrasyonu için sıfırdan oluşturulmuş bir test otomasyon altyapısıdır.

## 🚀 Özellikler

- **API Testleri**: REST API'ler için kapsamlı test senaryoları
- **Veritabanı Testleri**: MySQL, PostgreSQL ve H2 veritabanları için test desteği
- **Entegrasyon Testleri**: API ve veritabanı entegrasyon testleri
- **Test Raporlama**: Detaylı test raporları
- **Çoklu Ortam Desteği**: Dev, Test, Prod ortamları için konfigürasyon
- **Logging**: Kapsamlı loglama sistemi

## 📋 Gereksinimler

- Java 18 veya üzeri
- Maven 3.6 veya üzeri
- MySQL/PostgreSQL (opsiyonel, H2 in-memory database varsayılan)

## 🛠️ Kurulum

1. Projeyi klonlayın:
```bash
git clone <repository-url>
cd karate-yeni
```

2. Bağımlılıkları yükleyin:
```bash
mvn clean install
```

3. Testleri çalıştırın:
```bash
mvn test
```

## 📁 Proje Yapısı

```
karate-yeni/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/karate/utils/
│   │   │       ├── DatabaseHelper.java
│   │   │       └── ApiHelper.java
│   │   └── resources/
│   └── test/
│       ├── java/
│       │   └── com/karate/tests/
│       │       ├── api/
│       │       │   ├── UserApiTest.feature
│       │       │   └── PostApiTest.feature
│       │       ├── database/
│       │       │   └── DatabaseTest.feature
│       │       ├── integration/
│       │       │   └── ApiDatabaseIntegrationTest.feature
│       │       ├── ApiTestRunner.java
│       │       ├── DatabaseTestRunner.java
│       │       └── IntegrationTestRunner.java
│       └── resources/
│           ├── karate-config.js
│           └── logback-test.xml
├── pom.xml
└── README.md
```

## 🧪 Test Kategorileri

### 1. API Testleri
- **UserApiTest.feature**: Kullanıcı CRUD işlemleri
- **PostApiTest.feature**: Post CRUD işlemleri

### 2. Veritabanı Testleri
- **DatabaseTest.feature**: Veritabanı bağlantı ve işlem testleri

### 3. Entegrasyon Testleri
- **ApiDatabaseIntegrationTest.feature**: API ve veritabanı entegrasyon testleri

## 🔧 Konfigürasyon

### Ortam Konfigürasyonu

`src/test/resources/karate-config.js` dosyasında ortam ayarlarını yapabilirsiniz:

```javascript
var env = karate.env || 'dev'; // karate.env sistem özelliği

if (env === 'dev') {
    config.baseUrl = 'https://jsonplaceholder.typicode.com';
} else if (env === 'test') {
    config.baseUrl = 'https://api.test.example.com';
} else if (env === 'prod') {
    config.baseUrl = 'https://api.prod.example.com';
}
```

### Veritabanı Konfigürasyonu

Desteklenen veritabanları:
- **H2** (varsayılan, in-memory)
- **MySQL**
- **PostgreSQL**

Veritabanı ayarlarını `karate-config.js` dosyasında güncelleyin:

```javascript
dbConfig: {
    mysql: {
        url: 'jdbc:mysql://localhost:3306/testdb',
        username: 'root',
        password: 'password',
        driver: 'com.mysql.cj.jdbc.Driver'
    },
    postgresql: {
        url: 'jdbc:postgresql://localhost:5432/testdb',
        username: 'postgres',
        password: 'password',
        driver: 'org.postgresql.Driver'
    },
    h2: {
        url: 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1',
        username: 'sa',
        password: '',
        driver: 'org.h2.Driver'
    }
}
```

## 🚀 Test Çalıştırma

### Tüm Testleri Çalıştırma
```bash
mvn test
```

### Belirli Test Kategorisini Çalıştırma
```bash
# Sadece API testleri
mvn test -Dtest=ApiTestRunner

# Sadece veritabanı testleri
mvn test -Dtest=DatabaseTestRunner

# Sadece entegrasyon testleri
mvn test -Dtest=IntegrationTestRunner
```

### Belirli Ortamda Test Çalıştırma
```bash
# Dev ortamında
mvn test -Dkarate.env=dev

# Test ortamında
mvn test -Dkarate.env=test

# Prod ortamında
mvn test -Dkarate.env=prod
```

### Belirli Tag'li Testleri Çalıştırma
```bash
# Sadece @smoke tag'li testler
mvn test -Dkarate.options="--tags @smoke"

# @ignore tag'li testler hariç
mvn test -Dkarate.options="--tags ~@ignore"
```

## 📊 Test Raporları

Test çalıştırıldıktan sonra raporlar şu konumlarda bulunur:
- **Karate Raporları**: `target/karate-reports/`
- **Surefire Raporları**: `target/surefire-reports/`
- **Log Dosyaları**: `target/karate.log`

## 🛠️ Yardımcı Sınıflar

### DatabaseHelper
Veritabanı işlemleri için yardımcı sınıf:
- Bağlantı yönetimi
- SQL sorgu çalıştırma
- Tablo işlemleri
- Veri doğrulama

### ApiHelper
API testleri için yardımcı sınıf:
- Test verisi oluşturma
- JSON işlemleri
- Validasyon fonksiyonları
- Yardımcı metodlar

## 📝 Yeni Test Ekleme

### 1. Feature Dosyası Oluşturma
```gherkin
Feature: Yeni API Testleri
  Background:
    * url baseUrl

  Scenario: Test Senaryosu
    Given path '/endpoint'
    When method GET
    Then status 200
```

### 2. Test Runner'a Ekleme
```java
@Karate.Test
Karate testNewFeature() {
    return Karate.run("classpath:com/karate/tests/new/NewTest.feature").relativeTo(getClass());
}
```

## 🔍 Debug ve Logging

### Log Seviyelerini Ayarlama
`src/test/resources/logback-test.xml` dosyasında log seviyelerini ayarlayabilirsiniz:

```xml
<logger name="com.karate.utils.DatabaseHelper" level="DEBUG"/>
<logger name="com.karate.utils.ApiHelper" level="DEBUG"/>
```

### Karate Debug Modu
```bash
mvn test -Dkarate.options="--tags @debug"
```

## 🐛 Sorun Giderme

### Yaygın Sorunlar

1. **Veritabanı Bağlantı Hatası**
   - Veritabanı servisinin çalıştığından emin olun
   - Bağlantı bilgilerini kontrol edin
   - JDBC driver'ın doğru yüklendiğinden emin olun

2. **API Bağlantı Hatası**
   - Base URL'in doğru olduğundan emin olun
   - Network bağlantısını kontrol edin
   - API servisinin çalıştığından emin olun

3. **Test Başarısızlığı**
   - Log dosyalarını kontrol edin
   - Test verilerini doğrulayın
   - Ortam konfigürasyonunu kontrol edin

## 📚 Faydalı Linkler

- [Karate Framework Dokümantasyonu](https://github.com/karatelabs/karate)
- [Karate Examples](https://github.com/karatelabs/karate/tree/master/karate-demo)
- [JUnit 5 Dokümantasyonu](https://junit.org/junit5/docs/current/user-guide/)

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add some amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📞 İletişim

Sorularınız için issue açabilir veya iletişime geçebilirsiniz.
