import { ProductCard } from './ProductCard';
import type { ChatMessage as ChatMessageType } from '../types';

interface ChatMessageProps {
  message: ChatMessageType;
  onQuickReply?: (reply: string) => void;
}

export function ChatMessage({ message, onQuickReply }: ChatMessageProps) {
  const isBot = message.role === 'bot';

  return (
    <div className={`flex gap-3 mb-4 ${isBot ? 'items-start' : 'items-start flex-row-reverse'}`}>
      {isBot ? (
        <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-cyan-500 flex items-center justify-center shrink-0 shadow-md mt-1">
          <span className="text-white text-xs font-bold">AI</span>
        </div>
      ) : (
        <div className="w-8 h-8 rounded-full bg-gradient-to-br from-slate-600 to-slate-700 flex items-center justify-center shrink-0 shadow-md mt-1">
          <span className="text-white text-xs font-bold">You</span>
        </div>
      )}

      <div className={`flex flex-col gap-3 max-w-[85%] ${isBot ? 'items-start' : 'items-end'}`}>
        {message.text && (
          <div
            className={`px-4 py-3 rounded-2xl shadow-sm text-sm leading-relaxed whitespace-pre-line ${
              isBot
                ? 'bg-white text-gray-800 rounded-tl-sm border border-gray-100'
                : 'bg-blue-600 text-white rounded-tr-sm'
            }`}
          >
            {message.text}
          </div>
        )}

        {message.products && message.products.length > 0 && (
          <div className="flex flex-wrap gap-3 max-w-full">
            {message.products.map((product) => (
              <ProductCard key={product.id} product={product} />
            ))}
          </div>
        )}

        {message.quickReplies && message.quickReplies.length > 0 && onQuickReply && (
          <div className="flex flex-wrap gap-2 mt-1">
            {message.quickReplies.map((reply) => (
              <button
                key={reply}
                onClick={() => onQuickReply(reply)}
                className="text-xs font-medium px-3 py-1.5 rounded-full border border-blue-200 bg-blue-50 text-blue-700 hover:bg-blue-100 hover:border-blue-300 transition-colors duration-150"
              >
                {reply}
              </button>
            ))}
          </div>
        )}

        <span className="text-[10px] text-gray-400 px-1">
          {message.timestamp.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
        </span>
      </div>
    </div>
  );
}
