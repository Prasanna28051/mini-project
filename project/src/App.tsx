import { useState, useRef, useEffect, useCallback } from 'react';
import { Bot, Sparkles, RefreshCw, ChevronDown, MessageSquare } from 'lucide-react';
import { ChatMessage } from './components/ChatMessage';
import { ChatInput } from './components/ChatInput';
import { TypingIndicator } from './components/TypingIndicator';
import { processMessage, getWelcomeMessage } from './lib/conversationEngine';
import type { ChatMessage as ChatMessageType, ConversationState } from './types';

function generateId(): string {
  return Math.random().toString(36).slice(2) + Date.now().toString(36);
}

export default function App() {
  const [messages, setMessages] = useState<ChatMessageType[]>([]);
  const [conversationState, setConversationState] = useState<ConversationState>({ stage: 'welcome' });
  const [isTyping, setIsTyping] = useState(false);
  const [showScrollBtn, setShowScrollBtn] = useState(false);
  const bottomRef = useRef<HTMLDivElement>(null);
  const chatRef = useRef<HTMLDivElement>(null);

  const scrollToBottom = useCallback((smooth = true) => {
    bottomRef.current?.scrollIntoView({ behavior: smooth ? 'smooth' : 'auto' });
  }, []);

  useEffect(() => {
    const welcome = getWelcomeMessage();
    const welcomeMsg: ChatMessageType = {
      id: generateId(),
      role: 'bot',
      text: welcome.text,
      quickReplies: welcome.quickReplies,
      timestamp: new Date(),
    };
    setMessages([welcomeMsg]);
    setConversationState(welcome.newState);
  }, []);

  useEffect(() => {
    scrollToBottom();
  }, [messages, isTyping, scrollToBottom]);

  const handleScroll = () => {
    if (!chatRef.current) return;
    const { scrollTop, scrollHeight, clientHeight } = chatRef.current;
    setShowScrollBtn(scrollHeight - scrollTop - clientHeight > 100);
  };

  const addUserMessage = (text: string) => {
    const msg: ChatMessageType = {
      id: generateId(),
      role: 'user',
      text,
      timestamp: new Date(),
    };
    setMessages((prev) => prev.map((m) => ({ ...m, quickReplies: undefined })).concat(msg));
  };

  const addBotMessage = (text: string, products?: ChatMessageType['products'], quickReplies?: string[]) => {
    const msg: ChatMessageType = {
      id: generateId(),
      role: 'bot',
      text,
      products,
      quickReplies,
      timestamp: new Date(),
    };
    setMessages((prev) => [...prev, msg]);
  };

  const handleSend = async (text: string) => {
    if (isTyping) return;

    addUserMessage(text);
    setIsTyping(true);

    await new Promise((r) => setTimeout(r, 800 + Math.random() * 700));

    try {
      const response = await processMessage(text, conversationState);
      setIsTyping(false);
      addBotMessage(response.text, response.products, response.quickReplies);
      setConversationState(response.newState);
    } catch {
      setIsTyping(false);
      addBotMessage(
        'Oops! Something went wrong on my end. Please try again.',
        undefined,
        ['Start Over']
      );
    }
  };

  const handleReset = () => {
    const welcome = getWelcomeMessage();
    const welcomeMsg: ChatMessageType = {
      id: generateId(),
      role: 'bot',
      text: welcome.text,
      quickReplies: welcome.quickReplies,
      timestamp: new Date(),
    };
    setMessages([welcomeMsg]);
    setConversationState(welcome.newState);
    setIsTyping(false);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-100 via-blue-50 to-cyan-50 flex flex-col items-center justify-center p-3">
      <div className="w-full max-w-2xl flex flex-col relative" style={{ height: 'calc(100vh - 1.5rem)', maxHeight: '920px' }}>

        <div className="bg-gradient-to-r from-blue-600 via-blue-700 to-cyan-600 rounded-t-3xl px-5 py-4 shadow-lg">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-2xl bg-white/20 backdrop-blur-sm flex items-center justify-center shadow-inner">
                <Bot className="w-6 h-6 text-white" />
              </div>
              <div>
                <h1 className="text-white font-bold text-sm leading-tight">
                  Conversational Product Recommendation
                </h1>
                <div className="flex items-center gap-1.5 mt-0.5">
                  <div className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
                  <span className="text-blue-100 text-xs">AI Advisor • Online</span>
                  <Sparkles className="w-3 h-3 text-yellow-300 ml-1" />
                  <span className="text-blue-200 text-xs">GPT-2 Powered</span>
                </div>
              </div>
            </div>
            <button
              onClick={handleReset}
              title="New conversation"
              className="w-9 h-9 rounded-xl bg-white/15 hover:bg-white/25 flex items-center justify-center transition-colors duration-200"
            >
              <RefreshCw className="w-4 h-4 text-white" />
            </button>
          </div>

          <div className="flex gap-1.5 mt-3 flex-wrap">
            {['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'].map((cat) => (
              <button
                key={cat}
                onClick={() => !isTyping && handleSend(cat)}
                disabled={isTyping}
                className="text-xs text-blue-100 hover:text-white border border-white/20 hover:border-white/40 bg-white/10 hover:bg-white/20 rounded-full px-3 py-1 transition-all duration-150 disabled:opacity-40"
              >
                {cat}
              </button>
            ))}
          </div>
        </div>

        <div
          ref={chatRef}
          onScroll={handleScroll}
          className="flex-1 overflow-y-auto bg-slate-50/80 backdrop-blur-sm px-4 py-5"
          style={{ scrollbarWidth: 'thin', scrollbarColor: '#CBD5E1 transparent' }}
        >
          {messages.length === 0 && (
            <div className="flex flex-col items-center justify-center h-full gap-3 text-gray-400">
              <MessageSquare className="w-10 h-10 text-gray-300" />
              <p className="text-sm">Starting conversation...</p>
            </div>
          )}

          {messages.map((message) => (
            <ChatMessage
              key={message.id}
              message={message}
              onQuickReply={!isTyping ? handleSend : undefined}
            />
          ))}

          {isTyping && <TypingIndicator />}

          <div ref={bottomRef} />
        </div>

        {showScrollBtn && (
          <button
            onClick={() => scrollToBottom()}
            className="absolute bottom-28 right-6 w-9 h-9 bg-white rounded-full shadow-lg border border-gray-200 flex items-center justify-center hover:bg-gray-50 transition-colors z-10"
          >
            <ChevronDown className="w-4 h-4 text-gray-600" />
          </button>
        )}

        <div className="bg-white border-t border-gray-100 px-4 py-3 rounded-b-3xl shadow-xl">
          <ChatInput onSend={handleSend} disabled={isTyping} />
          <p className="text-center text-[10px] text-gray-400 mt-2 leading-relaxed">
            Ask for mobiles, laptops, tablets, headphones & earphones · All prices in ₹ INR
          </p>
        </div>
      </div>
    </div>
  );
}
