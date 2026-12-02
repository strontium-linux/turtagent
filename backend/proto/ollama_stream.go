package proto

import (
	"context"
	"fmt"
	"log"
	"turtagent/backend/internal/db"
	"turtagent/backend/internal/ollama"
	pb "turtagent/backend/protobuf"

	"github.com/ollama/ollama/api"
)

type Server struct {
	pb.UnimplementedTurtAgentStreamServiceServer
	Ollama   *ollama.OllamaRequest
	Database *db.DatabaseReceiver
}

func (s *Server) GenerateResponse(req *pb.PromptRequest, stream pb.TurtAgentStreamService_GenerateResponseServer) error {
	ctx := stream.Context()

	var history []api.Message

	conversation, err := s.Database.GetConversationItem(req.Id)
	if err != nil {
		log.Print(err)
		history = []api.Message{}
	} else {
		for _, item := range conversation.History {
			userMessage := api.Message{
				Role:    "user",
				Content: item.User,
			}
			assistantMessage := api.Message{
				Role:    "assistant",
				Content: item.Assistant.Text,
			}
			history = append(history, userMessage)
			history = append(history, assistantMessage)
		}
	}

	generr := s.Ollama.GenerateFromText(history, req.Prompt, func(chunk string, isThinking bool) error {
		select {
		case <-ctx.Done():
			fmt.Println("Client stopped the stream.")
			return context.Canceled
		default:
		}

		return stream.Send(&pb.PromptResponse{
			TextChunk:  chunk,
			IsThinking: isThinking,
			IsFinal:    false,
		})
	})

	if generr != nil {
		return generr
	}

	return stream.Send(&pb.PromptResponse{
		IsFinal: true,
	})
}
