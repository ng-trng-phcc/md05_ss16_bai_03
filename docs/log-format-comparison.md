# So sánh thực tế

| Chỉ số | Plaintext | JSON |
|---|---:|---:|
| Số dòng vật lý của event exception | 53 | 1 |
| Tổng bytes console trong lần chạy | 7.889 | 12.735 |
| JSON object hợp lệ | Không áp dụng | 26 |
| Dòng JSON không hợp lệ / trống | Không áp dụng | 0 / 0 |
| Số dòng stack trace sau giải mã | 52 | 52 |

Hai lần chạy cùng JAR và cùng chuỗi request nhưng metadata và định dạng khác nhau; đây không phải phép đo khẳng định JSON tiết kiệm dung lượng. JSON thường tăng chi phí lưu trữ do metadata và tên trường lặp lại. Plaintext có thể được xử lý bằng multiline và parser; JSON tạo cấu trúc và ranh giới event rõ ràng hơn. Dữ liệu gốc tại [plaintext](evidence/plaintext-baseline.log), [NDJSON](evidence/structured-json.log); phần stack đã giải mã là [bản dẫn xuất](evidence/decoded-stack-trace.txt).
