package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"os/signal"
	"syscall"

	"github.com/aivo/indexer/internal/listener"
	"github.com/aivo/indexer/internal/parser"
	"github.com/aivo/indexer/internal/store"
	"github.com/ethereum/go-ethereum/ethclient"
	"github.com/joho/godotenv"
)

func main() {
	fmt.Println("🚀 Aivo Indexer (RZUNA Engine) starting...")

	// 1. Load configuration from .env
	err := godotenv.Load("../../.env")
	if err != nil {
		fmt.Println("ℹ️  Note: .env file not found, using system environment variables")
	}

	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "host=localhost user=aivo_user password=aivo_password dbname=aivo_db port=5432 sslmode=disable"
	}
	
	redisAddr := os.Getenv("REDIS_URL")
	if redisAddr == "" {
		redisAddr = "localhost:6379"
	}

	rpcURL := os.Getenv("MONAD_RPC_URL")
	if rpcURL == "" {
		rpcURL = "https://monad-testnet.core.chainstack.com/8b8cfbbe0bb57d05c24163a0edc1bc6d"
	}

	wssURL := os.Getenv("MONAD_WSS_URL")
	if wssURL == "" {
		wssURL = "wss://monad-testnet.core.chainstack.com/8b8cfbbe0bb57d05c24163a0edc1bc6d"
	}

	arenaAddress := os.Getenv("ARENA_ADDRESS")
	if arenaAddress == "" {
		arenaAddress = "0x0000000000000000000000000000000000000000"
	}

	vaultAddress := os.Getenv("VAULT_ADDRESS")
	if vaultAddress == "" {
		vaultAddress = "0x0000000000000000000000000000000000000000"
	}

	startBlockStr := os.Getenv("INDEXER_START_BLOCK")
	var startBlock uint64
	if startBlockStr != "" {
		fmt.Sscanf(startBlockStr, "%d", &startBlock)
	}

	// 2. Connect to Persistence (Postgres)
	s, err := store.NewPostgresStore(dsn)
	if err != nil {
		log.Fatalf("❌ Failed to connect to Postgres: %v", err)
	}

	// 3. Connect to Cache (Redis)
	rs, err := store.NewRedisStore(redisAddr, "", 0)
	if err != nil {
		log.Fatalf("❌ Failed to connect to Redis: %v", err)
	}

	// 4. Initialize RPC Client (Auto-Fallback: WSS → HTTP)
	client, err := ethclient.Dial(wssURL)
	if err != nil {
		log.Printf("⚠️  WebSocket RPC unavailable: %v. Falling back to HTTP...", err)
		client, err = ethclient.Dial(rpcURL)
		if err != nil {
			log.Fatalf("❌ Failed to connect to any RPC: %v", err)
		}
	}

	pArena, err := parser.NewArenaParser(client, arenaAddress, s, rs)
	if err != nil {
		log.Fatalf("❌ Failed to initialize ArenaParser: %v", err)
	}

	pVault, err := parser.NewVaultParser(vaultAddress, s)
	if err != nil {
		log.Fatalf("❌ Failed to initialize VaultParser: %v", err)
	}

	parsers := []parser.ContractParser{pArena, pVault}

	// 5. Initialize Listener (The Sovereign Standard)
	l, err := listener.NewBlockListener(client, rpcURL, 2, rs, s, parsers, startBlock)
	if err != nil {
		log.Fatalf("❌ Failed to initialize BlockListener: %v", err)
	}

	// 6. Setup graceful shutdown
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)

	go func() {
		<-sigChan
		fmt.Println("\n🛑 Shutting down RZUNA Engine...")
		cancel()
	}()

	// Start the listener loop
	l.Start(ctx)
}
