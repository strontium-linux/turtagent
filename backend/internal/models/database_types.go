package models

type AssistantMessage struct {
	IsThinking bool   `json:"isThinking"`
	Text       string `json:"text"`
}

type ChatMessage struct {
	Assistant AssistantMessage `json:"assistant"`
	User      string           `json:"user"`
}

type ConversationItem struct {
	Id          string        `json:"id"`
	Title       string        `json:"title"`
	History     []ChatMessage `json:"history"`
	LastUpdated string        `json:"lastUpdated"`
}
