# Kết quả thực tế

| Kiểm tra | Kỳ vọng | Thực tế | Trạng thái |
|---|---|---|---|
| Encoder | Resolved | 8.1, packaged | PASS |
| Tương thích | Compatible | Boot 3.5.16, Logback 1.5.34, Jackson 2.21.x; build và chạy thành công | PASS |
| Build và controller test | Thành công | 1 test, 0 lỗi/thất bại | PASS |
| INFO / exception / sau đó | 200 / 500 / 200 | 200 / 500 / 200 | PASS |
| Plaintext exception | Multiline | 53 dòng vật lý | PASS |
| JSON | Valid objects | 26/26 | PASS |
| JSON sai / dòng trống | 0 / 0 | 0 / 0 | PASS |
| Exception | ERROR, stack_trace, nested cause | Có, thực tế | PASS |
| Exception vật lý | 1 dòng | 1 | PASS |
| Stack trace giải mã | Nhiều dòng | 52 dòng | PASS |
| Hai appender | JSON | Console và file giống nhau, 26 object | PASS |

Xem [validator](evidence/json-validation.txt), [HTTP](evidence/http-verification.txt), [summary](evidence/verification-summary.txt). Hai ERROR khác là probe cố ý kế thừa từ bài 01, không phải lỗi khởi động.

## SHA-256 ảnh bằng chứng

- `b52a51094d846709ed78c36a385d7b077653c1ea448fe4b59f663be5251b23cb` — `01_original_plaintext_encoder.png`
- `de16ed6f1b7e60e647f4b2d8f91bc16a75fc2048d6d6dd04b111a12f45e7a6f2` — `02_logstash_encoder_dependency.png`
- `69d5c589f7b97f081f6fb89bc44c4e0462752bca6847c6ec2fd120d7e9a2ea07` — `03_logging_dependency_tree.png`
- `6e95f4f24beeb6e13d95e7adc262e5a74b624937a53490d167ba09884e0a7461` — `04_json_encoder_configuration.png`
- `2a76235392e931038b0aa64a8d53a0d834e4ec6546fcf05b100672d36c245b85` — `05_exception_test_controller.png`
- `0c75f0e25629298c5bdec4b8fe8f5383c0b55e87632841c7a77936609acbf1a3` — `06_plaintext_multiline_exception.png`
- `7e8ab614246bf36bc85768beaa431a4561a6d60f1fbe2c6a5e064c058356e361` — `07_controller_http_verification.png`
- `e5f760fa189bf52691694a8dfdcf27166dba9d5e550d5abca6175027127c2a47` — `08_structured_json_log_output.png`
- `d8f51730ada1722e9b75185cc95e0b9366ec0e1671678ec4cba4044a7e904048` — `09_json_stack_trace_field.png`
- `84674d73b3f2ff622034018b7cc787ca5c0886ab0e16c1f7568e2ed97e7da4c6` — `10_decoded_exception_stack_trace.png`
- `6b471088e82377b9fdf26bfbbdc96e10dec1529f6ec7abf1456ce1ec18c0d07d` — `11_single_line_json_validation.png`
- `3fd2419742045b8c555e89aee04af5964bb98463ce4048430c87327a7a308b62` — `12_json_logging_verification_passed.png`
