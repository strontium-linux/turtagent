package main

import (
	"fmt"
	"log"
	"net"
	"net/http"
	"turtagent/backend/internal/db"
	"turtagent/backend/internal/mouse"
	"turtagent/backend/internal/ollama"
	"turtagent/backend/proto"
	"turtagent/backend/server"

	pb "turtagent/backend/protobuf"

	"google.golang.org/grpc"
)

func main() {
	ollamaRegistry := ollama.InitializeOllama()

	port := ":50707"
	listener, err := net.Listen("tcp", port)
	if err != nil {
		log.Fatalf("Failed to bind to port %s", err)
	}

	go mouse.DetectMouse()

	mux := http.NewServeMux()

	r, err := db.InitDb()
	if err != nil {
		log.Fatal(err)
	}

	if conversationsHandler, err := server.InitConversationsHandler(r); err != nil {
		log.Fatalf("error while initiating conversations handler: %v", err)
	} else {
		mux.HandleFunc("/conversations/get", conversationsHandler.Get)
		mux.HandleFunc("/conversations/add", conversationsHandler.Add)
		mux.HandleFunc("/conversations/delete", conversationsHandler.Delete)
	}

	go func() {
		port := "8080"
		http.ListenAndServe("localhost:"+port, mux)
		log.Printf("http server listening on port %s", port)
	}()

	grpcServer := grpc.NewServer()

	turtAgentServer := &proto.Server{
		Ollama:   ollamaRegistry,
		Database: r,
	}

	pb.RegisterTurtAgentStreamServiceServer(grpcServer, turtAgentServer)

	fmt.Printf("TurtAgent backend server listening on: %s\n", port)
	if err := grpcServer.Serve(listener); err != nil {
		log.Fatalf("Failed to start gRPC engine: %v\n", err)
	}
}
