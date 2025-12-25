# 03. How to Run (Cách chạy dự án)

---

## 🇻🇳 Tiếng Việt

### 1. Cài đặt & Build Hợp đồng

Trước hết, bạn cần cài đặt `aiken`.

```bash
# Tại thư mục gốc (milestone-escrow)
aiken check   # Chạy test để đảm bảo mọi thứ OK
aiken build   # Tạo ra file plutus.json
```

### 2. Chuẩn bị môi trường Off-chain

Chúng ta dùng Node.js để chạy kịch bản.

```bash
cd offchain
npm install
```

### 3. Cấu hình (Tùy chọn)

Để chạy thật trên mạng Testnet (Preprod), bạn cần có API Key của Blockfrost.

- Tạo file `.env` trong thư mục `offchain`.
- Điền Key và Mnemonic của ví:

```env
BLOCKFROST_KEY=preprod...
FUNDER_MNEMONIC=word1 word2 ...
REVIEWER_MNEMONIC=word1 word2 ...
```

### 4. Chạy kịch bản

```bash
# Khóa tiền (Lock)
npx ts-node src/lock.ts

# Giải ngân (Release)
npx ts-node src/release.ts
```

_Lưu ý: Trong code hiện tại, chúng ta đang chạy ở chế độ mô phỏng (không gửi lên mạng thật nếu thiếu Provider)._

---

## 🇺🇸 English

### 1. Install & Build Contract

First, ensure `aiken` is installed.

```bash
# At root folder (milestone-escrow)
aiken check   # Run tests to ensure everything is OK
aiken build   # Generate plutus.json
```

### 2. Validate Off-chain Environment

We use Node.js to run scripts.

```bash
cd offchain
npm install
```

### 3. Configuration (Optional)

To run on real Testnet (Preprod), you need a Blockfrost API Key.

- Create a `.env` file in `offchain` folder.
- Fill in Key and Wallet Mnemonic:

```env
BLOCKFROST_KEY=preprod...
FUNDER_MNEMONIC=word1 word2 ...
REVIEWER_MNEMONIC=word1 word2 ...
```

### 4. Run Scripts

```bash
# Lock funds
npx ts-node src/lock.ts

# Release funds
npx ts-node src/release.ts
```

_Note: The current code runs in simulation mode (won't submit to chain if Provider is missing)._
