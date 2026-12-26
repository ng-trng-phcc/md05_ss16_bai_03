# Session 16 — Bài 03: Structured JSON logging

Fixture Spring Boot kế thừa bài 02 commit `766d766052b06662dcf643eada6550f2408e381b` (và các profile của bài 01). Ứng dụng dùng Java 21, Boot 3.5.16, Logback 1.5.34, Jackson 2.21.x, `logstash-logback-encoder` 8.1. Phiên bản 8.1 dùng Jackson 2 và đã được build/test/chạy cùng dependency tree thực tế; 9.0 chuyển sang Jackson 3.

Encoder plaintext gốc:
```xml
<encoder>
    <pattern>%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
</encoder>
```

Plaintext không có trường cấu trúc sẵn và exception thường trải qua nhiều dòng; collector có thể dùng multiline/parser để xử lý, nhưng NDJSON giúp giữ ranh giới event. Dependency:
```xml
<dependency>
    <groupId>net.logstash.logback</groupId>
    <artifactId>logstash-logback-encoder</artifactId>
    <version>8.1</version>
</dependency>
```

Cấu hình cuối đầy đủ, giữ rolling policy bài 02:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
    <springProperty scope="context" name="LOG_DIR" source="demo.rotation.log-dir" defaultValue="logs"/>
    <appender name="CONSOLE" class="ch.qos.logback.core.ConsoleAppender">
        <encoder class="net.logstash.logback.encoder.LogstashEncoder"/>
    </appender>
    <appender name="FILE" class="ch.qos.logback.core.rolling.RollingFileAppender">
        <file>${LOG_DIR}/app.log</file>
        <append>true</append>
        <rollingPolicy class="ch.qos.logback.core.rolling.SizeAndTimeBasedRollingPolicy">
            <fileNamePattern>${LOG_DIR}/app-%d{yyyy-MM-dd}.%i.log</fileNamePattern>
            <maxFileSize>10MB</maxFileSize>
            <maxHistory>30</maxHistory>
        </rollingPolicy>
        <encoder class="net.logstash.logback.encoder.LogstashEncoder"/>
    </appender>
    <root level="INFO">
        <appender-ref ref="CONSOLE"/>
        <appender-ref ref="FILE"/>
    </root>
</configuration>
```

```text
Spring Boot → SLF4J → Logback → LogstashEncoder → NDJSON
    → Filebeat → Logstash (tùy chọn) → Elasticsearch → Kibana
```

`GET /api/logs/info` thực tế trả `200 {"status":"ok"}`; `/api/logs/exception` cố ý trả HTTP 500 và JSON thông báo an toàn; request INFO sau đó vẫn trả 200. [Controller](src/main/java/com/example/loggingdemo/controller/LoggingDemoController.java) truyền Throwable và nguyên nhân thật vào `log.error`. Đây là endpoint giáo dục trên loopback, không phải dịch vụ production.

LogstashEncoder serialize mỗi event thành một object JSON có timestamp, message, logger, thread và level. Khi truyền Throwable, stack trace nằm trong trường `stack_trace`; newline nội bộ được escape để toàn bộ event chiếm một dòng vật lý. Sau JSON parsing nó trở lại stack trace nhiều dòng.

Lần chạy thực tế: plaintext exception 53 dòng vật lý; JSON exception 1 dòng, stack giải mã 52 dòng, có IllegalStateException, frame thật và nguyên nhân IllegalArgumentException. Validator kiểm 26 dòng, 26 object hợp lệ, 0 lỗi và 0 dòng trống; console và rolling file giống nhau. Log JSON có thể lớn hơn plaintext; không khẳng định tiết kiệm dung lượng. Filebeat/ELK chỉ là tích hợp tương lai, chưa được triển khai.

```bash
mvn clean package
scripts/verify-structured-logging.sh
```

Script chọn port loopback trống, chạy baseline rồi JSON, thực hiện ba request, kiểm chứng và chỉ dừng PID của ứng dụng. [Log gốc](docs/evidence/structured-json.log), [HTTP](docs/evidence/http-verification.txt), [kết quả](docs/verification-results.md), [so sánh](docs/log-format-comparison.md), [nghiên cứu](docs/research-notes.md), [báo cáo](docs/structured-logging-report.md).

Ví dụ INFO thực tế (một dòng gốc):
```json
{"@timestamp":"2026-12-26T19:32:44.107468307+07:00","@version":"1","message":"JSON_INFO_PROBE: normal request processed","logger_name":"com.example.loggingdemo.controller.LoggingDemoController","thread_name":"http-nio-127.0.0.1-51339-exec-2","level":"INFO","level_value":20000,"LOG_DIR":"logs/json-verification-78XEFe"}
```

## Ảnh bằng chứng

![01_original_plaintext_encoder](homework/session_16/exercise_03/01_original_plaintext_encoder.png)

![02_logstash_encoder_dependency](homework/session_16/exercise_03/02_logstash_encoder_dependency.png)

![03_logging_dependency_tree](homework/session_16/exercise_03/03_logging_dependency_tree.png)

![04_json_encoder_configuration](homework/session_16/exercise_03/04_json_encoder_configuration.png)

![05_exception_test_controller](homework/session_16/exercise_03/05_exception_test_controller.png)

![06_plaintext_multiline_exception](homework/session_16/exercise_03/06_plaintext_multiline_exception.png)

![07_controller_http_verification](homework/session_16/exercise_03/07_controller_http_verification.png)

![08_structured_json_log_output](homework/session_16/exercise_03/08_structured_json_log_output.png)

![09_json_stack_trace_field](homework/session_16/exercise_03/09_json_stack_trace_field.png)

![10_decoded_exception_stack_trace](homework/session_16/exercise_03/10_decoded_exception_stack_trace.png)

![11_single_line_json_validation](homework/session_16/exercise_03/11_single_line_json_validation.png)

![12_json_logging_verification_passed](homework/session_16/exercise_03/12_json_logging_verification_passed.png)

