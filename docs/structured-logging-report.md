# Báo cáo structured logging

Nguồn kế thừa commit `766d766052b06662dcf643eada6550f2408e381b` của SS16 bài 02, bao gồm các profile và rolling policy bài 01/02; hai workspace nguồn không bị sửa. Spring Boot 3.5.16, Java 21.0.13.1, Logback 1.5.34, encoder 8.1, Jackson databind/core 2.21.4, annotations 2.21, Maven 3.10.1. Chi tiết tương thích và tài liệu trong [research-notes.md](research-notes.md).

Cấu hình encoder plaintext gốc:
```xml
<encoder>
    <pattern>%d{HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
</encoder>
```
Plaintext không có trường tường minh và stack trace có thể trải trên nhiều dòng vật lý; collector theo dòng có thể tách sai sự kiện nếu không cấu hình multiline. Filebeat vẫn có thể xử lý plaintext bằng pipeline phù hợp.

Cấu hình cuối đầy đủ:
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

Cả console và RollingFileAppender đều dùng `net.logstash.logback.encoder.LogstashEncoder`; file tiếp tục dùng SizeAndTimeBasedRollingPolicy 10MB / 30 kỳ ngày. Thư mục test riêng được chọn bằng `demo.rotation.log-dir`, mặc định vẫn `logs`. Banner tắt, không ghi stdout trực tiếp trong ứng dụng thông thường; stderr của hai lần chạy rỗng. Profile prod đặt root và com.example INFO; dev vẫn DEBUG.

`GET /api/logs/info` ghi INFO, trả 200. `GET /api/logs/exception` cố ý ném IllegalStateException có nguyên nhân IllegalArgumentException, truyền Throwable trực tiếp vào `log.error`, trả 500 có kiểm soát không chứa stack trace; một request INFO tiếp theo trả 200. Đây là endpoint demo chỉ bind loopback, không để chạy lâu.

Các trường thực tế: `@timestamp`, `@version`, `message`, `logger_name`, `thread_name`, `level`, `level_value`, `LOG_DIR`; event exception thêm `stack_trace`. Encoder serialize Throwable thật. Trong raw NDJSON, newline/tab nội bộ được escape thành `\n`/`\t`, do đó event chỉ chiếm một dòng vật lý; sau giải mã stack trace nhiều dòng. Không lọc hay định dạng lại log NDJSON gốc. Các frame chung được biểu diễn theo quy ước Java `... common frames omitted`.

```text
Spring Boot → SLF4J → Logback → LogstashEncoder → NDJSON
   → Filebeat → Logstash (tùy chọn) → Elasticsearch → Kibana
```

Tương lai Filebeat có thể thu file, filestream NDJSON parser giải mã trường, Logstash tùy chọn enrich, Elasticsearch index và Kibana lọc theo trường; stack trace thuộc cùng event. Đây là kiến trúc minh họa, chưa chạy Filebeat/ELK và không sửa SS17.
