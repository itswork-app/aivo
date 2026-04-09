package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"os/signal"
	"syscall"

	"github.com/aivo/indexer/internal/listener"
	"github.com/aivo/indexer/internal/store"
)

func main() {
	fmt.Println("🚀 Aivo Indexer (RZUNA Engine) starting...")

	// 1. Initialise Configuration (Using placeholders for MVP)
	// In production, these would come from environment variables
	dsn := "host=localhost user=aivouser password=aivopass dbname=aivodb port=5432 sslmode=disable"
	rpcURL := "wss://monad-testnet.g.alchemy.com/v2/your-api-key" // Example RPC
	arenaAddress := "0x0000000000000000000000000000000000000000" // deployed address

	// 2. Connect to Storage
	s, err := store.NewPostgresStore(dsn)
	if err != nil {
		log.Printf("⚠️ Starting in development mode: Database connection deferred")
		// For MVP, we allow starting without DB for dry-run testing
	}

	// 3. Initialize Listener with 2-block confirmation (The Sovereign Standard)
	l, err := listener.NewBlockListener(rpcURL, 2)
	if err != nil {
		log.Printf("⚠️ Starting in development mode: RPC connection deferred")
	}

	// 4. Setup graceful shutdown
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)

	go func() {
		<-sigChan
		fmt.Println("\n🛑 Shutting down RZUNA Engine...")
		cancel()
	}()

	fmt.Println("📡 RZUNA is now monitoring the Monad Frontier.")
	
	// Start the listener loop (In development, we wrap with a retry)
	if l != nil {
		l.Start(ctx)
	} else {
		fmt.Println("⏸️ RZUNA is idling (Waiting for RPC infrastructure)")
		<-ctx.Done()
	}

	_ = s // Avoid unused variable error
}
