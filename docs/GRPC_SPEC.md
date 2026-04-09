# 🔌 gRPC Service Specification (Protobuf)
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Service Communication Overview
Dalam arsitektur microservices **aivo.sh**, komunikasi antar-layanan menggunakan **ConnectRPC** (gRPC-compatible). Semua layanan menggunakan Protocol Buffers (proto3) untuk menjamin latensi rendah dan konsistensi skema data.

---

## 2. Agent Service Definition (`agent.proto`)
Digunakan oleh Gateway untuk berinteraksi dengan Eliza OS AI Agent.

```protobuf
syntax = "proto3";

package aivo.agent.v1;

service AgentService {
  // Memicu analisis sentimen untuk token tertentu
  rpc AnalyzeToken(AnalyzeTokenRequest) returns (AnalyzeTokenResponse);
  
  // Mengirim perintah trading manual dari terminal ke agent
  rpc ExecuteTrade(TradeRequest) returns (TradeResponse);
  
  // Mengambil status kesehatan dan memori agent
  rpc GetAgentStatus(StatusRequest) returns (StatusResponse);
}

message AnalyzeTokenRequest {
  string token_address = 1;
}

message AnalyzeTokenResponse {
  int32 score = 1;              // Trust Score 0-100
  float confidence = 2;         // Confidence Level 0.0 - 1.0
  repeated string reasoning = 3; // Daftar logika analisis (Reasoning)
  string verdict = 4;           // Keputusan akhir (BUY/HOLD/SCAM)
  string sentiment_summary = 5;
}

message TradeRequest {
  string token_address = 1;
  string amount_monad = 2;
  string trade_type = 3; // "BUY" or "SELL"
}

message TradeResponse {
  string tx_hash = 1;
  bool success = 2;
  string message = 3;
}

message StatusRequest {
  string agent_id = 1;
}

message StatusResponse {
  bool is_active = 1;
  int32 processed_events = 2;
}
```

---

## 3. Indexer Stream Service (`indexer.proto`)
Digunakan untuk menyiarkan data blockchain Monad secara real-time.

```protobuf
syntax = "proto3";

package aivo.indexer.v1;

service IndexerService {
  // Stream data transaksi real-time dari Monad Network
  rpc StreamTrades(StreamRequest) returns (stream TradeEvent);
}

message StreamRequest {
  repeated string filter_tokens = 1; // Opsional: filter untuk token tertentu
}

message TradeEvent {
  string token_address = 1;
  string user_address = 2;
  string amount_monad = 3;
  string amount_token = 4;
  string type = 5;
  string timestamp = 6;
}
```

---

## 4. Shared Protobuf Types
Untuk konsistensi, kita mendefinisikan tipe data standar Monad:
- **`Address`**: String format `0x...` (Validated by Regex).
- **`BigInt`**: Dikirim sebagai `string` untuk mencegah kehilangan presisi pada JavaScript/Bun.

---

## 5. B2B & External Distribution
Meskipun Gateway menyediakan REST API untuk integrasi umum, gRPC diakses secara langsung oleh partner B2B premium:
- **Enterprise Data Feed**: Partner dapat berlangganan `StreamTrades` untuk mendapatkan raw trade data Monad secara real-time.
- **AI Model-as-a-Service**: Partner dapat menggunakan `AgentService` untuk melakukan validasi trust score pada token mereka sendiri.

---

## 6. Build & Generation Strategy

- **Repository**: Terpusat di `packages/proto`.
- **Generation**: Menggunakan `buf generate` untuk menghasilkan:
    - **TypeScript**: Client/server stubs untuk Gateway, Agent, dan Terminal.
    - **Go (Golang)**: Server stubs untuk Engine Indexer RZUNA.
- **Docker Integration**: Setiap microservice akan meng-copy paket `proto` saat proses build image.

---

> [!TIP]
> **Performance Note**: gRPC melalui HTTP/2 memungkinkan kita melakukan *multiplexing* banyak permintaan dalam satu koneksi TCP, yang jauh lebih efisien daripada REST API tradisional untuk komunikasi internal kita.

---

> [!NOTE]
> **Next steps**: Semua dokumen spesifikasi (Technical, AI, DB, Tokenomics, UI/UX, Zod, gRPC) sekarang telah lengkap. Apakah ada detail lain yang ingin Anda tambahkan, atau kita lanjut ke inisialisasi **Struktur Folder Monorepo V2.0**?
