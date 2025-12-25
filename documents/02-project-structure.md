# 02. Project Structure (Cấu trúc Dự án)

---

## 🇻🇳 Tiếng Việt

Dưới đây là các thư mục và tệp chính bạn cần quan tâm:

### 1. `validators/escrow.ak`

Đây là trái tim của dự án - mã nguồn Hợp đồng thông minh viết bằng ngôn ngữ **Aiken**.

- Nó định nghĩa logic: "Chữ ký nào là cần thiết?", "Tiền phải đi đâu?".
- Chứa các `test` unit để kiểm tra logic ngay khi lập trình.

### 2. `plutus.json`

Khi bạn chạy lệnh `aiken build`, tệp này được tạo ra. Nó là "bản thiết kế" (blueprint) của hợp đồng. Các ứng dụng bên ngoài (như ví, web app) cần tệp này để biết cách nói chuyện với hợp đồng.

### 3. `offchain/`

Thư mục này chứa mã nguồn để tương tác với blockchain (Off-chain code), sử dụng **MeshSDK** (viết bằng TypeScript).

- **`src/lock.ts`**: Kịch bản để Funder khóa tiền vào hợp đồng.
- **`src/release.ts`**: Kịch bản để Reviewer giải ngân.
- **`src/common.ts`**: Các công cụ chung (kết nối ví, đọc file `plutus.json`).

---

## 🇺🇸 English

Here are the main folders and files you need to know:

### 1. `validators/escrow.ak`

This is the heart of the project - the Smart Contract source code written in **Aiken**.

- It defines the logic: "Which signatures are needed?", "Where must the money go?".
- Contains unit `test`s to verify logic during development.

### 2. `plutus.json`

When you run `aiken build`, this file is generated. It is the "blueprint" of the contract. External apps (wallets, websites) need this file to know how to talk to the contract.

### 3. `offchain/`

This folder contains code to interact with the blockchain (Off-chain code), using **MeshSDK** (written in TypeScript).

- **`src/lock.ts`**: Script for Funder to lock funds into the contract.
- **`src/release.ts`**: Script for Reviewer to release funds.
- **`src/common.ts`**: Common utilities (wallet connection, reading `plutus.json`).
