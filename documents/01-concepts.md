# 01. Concepts: Milestone Escrow (Khái niệm: Giữ tiền theo Cột mốc)

---

## 🇻🇳 Tiếng Việt

### 1. Dự án này là gì?

"Milestone Escrow" (Ký quỹ theo cột mốc) là một ứng dụng phi tập trung (DApp) giúp quản lý quỹ cho các dự án. Thay vì đưa hết tiền một lần cho đội ngũ thực hiện, tiền được "khóa" vào một Hợp đồng thông minh (Smart Contract). Tiền chỉ được "mở khóa" từng phần khi người đánh giá (Reviewer) xác nhận cột mốc đã hoàn thành.

### 2. Mô hình E-UTxO trong Escrow

Trong Cardano, Smart Contract là một "bác bảo vệ" giữ tiền.

- **Datum (Dữ liệu)**: Giống như một tờ giấy ghi chú gắn kèm với cục tiền đang bị khóa. Trong dự án này, tờ giấy đó ghi:
  - Ai là người góp vốn (Funder)?
  - Ai là người nhận tiền (Contractor)?
  - Ai là người đánh giá (Reviewer)?
  - Hiện tại đang ở cột mốc số mấy?
- **Redeemer (Hành động)**: Là lời yêu cầu gửi đến bác bảo vệ.
  - **Release (Giải ngân)**: "Bác ơi, Reviewer đã ký tên rồi, cho tôi rút tiền cột mốc này nhé."
  - **Cancel (Hủy)**: "Dự án dừng lại, trả tiền dư về cho Funder."

### 3. Luồng hoạt động

1. **Funder** gửi tiền vào địa chỉ Hợp đồng (Script Address).
2. Khi đội ngũ làm xong việc, **Reviewer** kiểm tra.
3. Nếu OK, **Reviewer** dùng chìa khóa của mình ký vào giao dịch để Hợp đồng giải ngân (Release).
4. Hợp đồng kiểm tra chữ ký -> Trả một phần tiền cho Contractor -> Phần còn lại tự gửi lại vào Hợp đồng với Datum mới (cột mốc + 1).

---

## 🇺🇸 English

### 1. What is this project?

"Milestone Escrow" is a decentralized application (DApp) for managing project funds. Instead of giving all funds upfront to the team, funds are "locked" in a Smart Contract. Funds are only "unlocked" in portions when a Reviewer confirms that a milestone is complete.

### 2. E-UTxO Model in Escrow

In Cardano, the Smart Contract acts like a "Guard" holding the funds.

- **Datum**: Think of it as a sticky note attached to the locked funds. In this project, the note says:
  - Who is the Funder?
  - Who is the Contractor?
  - Who is the Reviewer?
  - Which milestone are we currently on?
- **Redeemer**: The request sent to the Guard.
  - **Release**: "Hey Guard, the Reviewer signed this, please let me withdraw the payment for this milestone."
  - **Cancel**: "Project is stopping, send remaining funds back to Funder."

### 3. Workflow

1. **Funder** sends funds to the Contract Address (Script Address).
2. When the team finishes work, **Reviewer** verifies it.
3. If OK, **Reviewer** uses their key to sign a transaction to Release funds.
4. Contract checks signature -> Pays a portion to Contractor -> Sends remainder back to Contract with updated Datum (milestone + 1).
