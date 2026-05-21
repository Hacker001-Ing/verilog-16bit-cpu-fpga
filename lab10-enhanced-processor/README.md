# Lab 10 code bundle

Bundle này gom toàn bộ code cho Lab 10 theo kiểu gần giống lab9: mỗi part có sẵn top-level, `proc.v`, và `inst_mem.v` đã nạp chương trình mẫu.

## Cấu trúc
- `part3/`: ld, st, and + LED/SW memory-mapped I/O
- `part4/`: thêm `seg7.v`, chương trình test HEX
- `part5/`: thêm branch + bộ test `sitbooboosit`
- `part6/`: chương trình counter ra LED, tốc độ đọc từ SW
- `part7/`: chương trình counter thập phân ra HEX, tốc độ đọc từ SW
- `rtl/`: bản dùng chung của `proc.v`, `part3.v`, `part4.v`, `part5.v`, `seg7.v`
- `programs/`: assembly source cho từng part
- `generated/`: file `.mif`, `.v`, `.lst` sinh từ assembler đơn giản
- `tools/simple_assembler.py`: assembler mini để chuyển `.s` -> `.mif` và `inst_mem.v`

## Lưu ý
- `inst_mem.v` trong bundle này là RAM tự viết theo style lab9: đọc bất đồng bộ, ghi đồng bộ.
- Nếu mày muốn bám đúng handout Quartus IP Catalog (`RAM:1-PORT` + `.mif`) thì có thể giữ nguyên `proc.v`/top-level và thay `inst_mem.v` bằng file IP-generated.
- `part5/` mặc định dùng chương trình test dài `sitbooboosit`. Nếu muốn test branch ngắn như Figure 19 thì dùng `inst_mem_branch_short.v` / `.mif` thay cho `inst_mem.v`.

## Một số giả định trong code
- `mv`, `add`, `sub`, `and` dùng immediate 9 bit zero-extend.
- `mvt rX, #0xABCD` lấy byte cao của hằng số, tức nạp `0xAB00`.
- `z` được cập nhật bởi `add`, `sub`, `and`; `c` chỉ được cập nhật bởi `add`, `sub`.
- `bcc` nhảy khi `c = 0`, `bcs` nhảy khi `c = 1`.

## Gợi ý dùng nhanh
- Part III: compile `part3/part3.v + proc.v + inst_mem.v`
- Part IV: compile `part4/part4.v + proc.v + seg7.v + inst_mem.v`
- Part V: compile `part5/part5.v + proc.v + seg7.v + inst_mem.v`
- Part VI: compile `part6/part6.v + proc.v + seg7.v + inst_mem.v`
- Part VII: compile `part7/part7.v + proc.v + seg7.v + inst_mem.v`
