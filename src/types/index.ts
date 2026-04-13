export type ProductCategory = 'mobile' | 'laptop' | 'tablet' | 'headphone' | 'earphone';
export type ProductSegment = 'budget' | 'mid-range' | 'premium' | 'flagship';

export interface Product {
  id: string;
  category: ProductCategory;
  name: string;
  brand: string;
  price: number;
  rating: number;
  description: string;
  image_url: string;
  specs: Record<string, string | number | boolean>;
  segment: ProductSegment;
}

export type MessageRole = 'user' | 'bot';

export interface ChatMessage {
  id: string;
  role: MessageRole;
  text?: string;
  products?: Product[];
  quickReplies?: string[];
  timestamp: Date;
}

export type ConversationStage =
  | 'welcome'
  | 'category'
  | 'budget'
  | 'brand'
  | 'results'
  | 'refine';

export interface ConversationState {
  stage: ConversationStage;
  category?: ProductCategory;
  budgetMin?: number;
  budgetMax?: number;
  brand?: string;
}

export interface BotResponse {
  text: string;
  products?: Product[];
  quickReplies?: string[];
  newState: ConversationState;
}
