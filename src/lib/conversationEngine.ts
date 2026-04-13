import { fetchProducts, fetchBrandsByCategory } from './productService';
import type { BotResponse, ConversationState, ProductCategory } from '../types';

const CATEGORY_KEYWORDS: Record<ProductCategory, string[]> = {
  mobile: ['mobile', 'phone', 'smartphone', 'iphone', 'android', 'handset'],
  laptop: ['laptop', 'notebook', 'macbook', 'computer', 'pc', 'chromebook', 'ultrabook'],
  tablet: ['tablet', 'ipad', 'tab', 'slate'],
  headphone: ['headphone', 'headset', 'over-ear', 'on-ear', 'over ear', 'on ear', 'cans'],
  earphone: ['earphone', 'earbud', 'tws', 'airpod', 'wireless earbud', 'in-ear', 'earpiece'],
};

const BRAND_ALIASES: Record<string, string> = {
  apple: 'Apple',
  samsung: 'Samsung',
  oneplus: 'OnePlus',
  'one plus': 'OnePlus',
  xiaomi: 'Xiaomi',
  mi: 'Xiaomi',
  redmi: 'Xiaomi',
  vivo: 'Vivo',
  hp: 'HP',
  dell: 'Dell',
  lenovo: 'Lenovo',
  asus: 'Asus',
  acer: 'Acer',
  sony: 'Sony',
  bose: 'Bose',
  jbl: 'JBL',
  boat: 'boAt',
  jabra: 'Jabra',
};

const CATEGORY_BUDGET_DEFAULTS: Record<ProductCategory, { min: number; max: number }> = {
  mobile: { min: 10000, max: 200000 },
  laptop: { min: 45000, max: 200000 },
  tablet: { min: 60000, max: 300000 },
  headphone: { min: 2000, max: 100000 },
  earphone: { min: 2000, max: 50000 },
};

function detectCategory(input: string): ProductCategory | null {
  const lower = input.toLowerCase();
  for (const [category, keywords] of Object.entries(CATEGORY_KEYWORDS)) {
    if (keywords.some((kw) => lower.includes(kw))) {
      return category as ProductCategory;
    }
  }
  return null;
}

function detectBrand(input: string): string | null {
  const lower = input.toLowerCase();
  if (['any', 'no preference', 'all', 'doesn\'t matter', 'doesn\'t matter', 'no', 'none', 'skip'].some(w => lower.includes(w))) {
    return 'any';
  }
  for (const [alias, brand] of Object.entries(BRAND_ALIASES)) {
    if (lower.includes(alias)) return brand;
  }
  return null;
}

function parseBudget(input: string): { min?: number; max?: number } | null {
  const lower = input.toLowerCase().replace(/,/g, '').replace(/₹/g, '').replace(/rs\.?/g, '').trim();

  const under = lower.match(/(?:under|below|less than|upto|up to|max|maximum)\s*(\d+)k?/);
  if (under) {
    const val = parseInt(under[1]) * (under[0].includes('k') ? 1000 : 1);
    return { min: 0, max: val };
  }

  const above = lower.match(/(?:above|over|more than|minimum|min|atleast|at least)\s*(\d+)k?/);
  if (above) {
    const val = parseInt(above[1]) * (above[0].includes('k') ? 1000 : 1);
    return { min: val };
  }

  const range = lower.match(/(\d+)k?\s*(?:to|-|–)\s*(\d+)k?/);
  if (range) {
    const min = parseInt(range[1]) * (range[0].toLowerCase().includes('k') ? 1000 : 1);
    const max = parseInt(range[2]) * (range[0].toLowerCase().includes('k') ? 1000 : 1);
    const actualMin = Math.min(min, max);
    const actualMax = Math.max(min, max);
    return { min: actualMin < 1000 ? actualMin * 1000 : actualMin, max: actualMax < 1000 ? actualMax * 1000 : actualMax };
  }

  if (lower.includes('budget') || lower.includes('cheap') || lower.includes('affordable') || lower.includes('economical')) {
    return { segment: 'budget' } as { min?: number; max?: number };
  }
  if (lower.includes('mid') || lower.includes('middle') || lower.includes('moderate')) {
    return { segment: 'mid-range' } as { min?: number; max?: number };
  }
  if (lower.includes('premium') || lower.includes('high end') || lower.includes('high-end')) {
    return { segment: 'premium' } as { min?: number; max?: number };
  }
  if (lower.includes('flagship') || lower.includes('top') || lower.includes('best') || lower.includes('luxury')) {
    return { segment: 'flagship' } as { min?: number; max?: number };
  }

  const single = lower.match(/(\d+)k?/);
  if (single) {
    let val = parseInt(single[1]);
    if (lower.includes('k') || val < 1000) val *= 1000;
    const margin = val * 0.3;
    return { min: Math.max(0, val - margin), max: val + margin };
  }

  return null;
}

function getBudgetRangeForSegment(category: ProductCategory, segment: string): { min: number; max: number } {
  const ranges: Record<ProductCategory, Record<string, { min: number; max: number }>> = {
    mobile: { budget: { min: 0, max: 22000 }, 'mid-range': { min: 22000, max: 55000 }, premium: { min: 55000, max: 100000 }, flagship: { min: 100000, max: 999999 } },
    laptop: { budget: { min: 0, max: 60000 }, 'mid-range': { min: 60000, max: 90000 }, premium: { min: 90000, max: 150000 }, flagship: { min: 150000, max: 999999 } },
    tablet: { budget: { min: 0, max: 75000 }, 'mid-range': { min: 75000, max: 100000 }, premium: { min: 100000, max: 150000 }, flagship: { min: 150000, max: 999999 } },
    headphone: { budget: { min: 0, max: 12000 }, 'mid-range': { min: 12000, max: 30000 }, premium: { min: 30000, max: 60000 }, flagship: { min: 60000, max: 999999 } },
    earphone: { budget: { min: 0, max: 8000 }, 'mid-range': { min: 8000, max: 20000 }, premium: { min: 20000, max: 999999 }, flagship: { min: 20000, max: 999999 } },
  };
  return ranges[category][segment] ?? CATEGORY_BUDGET_DEFAULTS[category];
}

function formatPrice(price: number): string {
  if (price >= 100000) return `₹${(price / 100000).toFixed(1)}L`;
  if (price >= 1000) return `₹${(price / 1000).toFixed(0)}K`;
  return `₹${price}`;
}

function getCategoryLabel(cat: ProductCategory): string {
  const labels: Record<ProductCategory, string> = {
    mobile: 'Mobile Phones',
    laptop: 'Laptops',
    tablet: 'Tablets',
    headphone: 'Headphones',
    earphone: 'Earphones',
  };
  return labels[cat];
}

function getBrandQuickReplies(brands: string[]): string[] {
  const replies = brands.slice(0, 5);
  replies.push('Any Brand');
  return replies;
}

export async function processMessage(
  input: string,
  state: ConversationState
): Promise<BotResponse> {
  const trimmed = input.trim();

  switch (state.stage) {
    case 'welcome':
    case 'category': {
      const category = detectCategory(trimmed);
      if (!category) {
        return {
          text: "I didn't quite catch that! Please choose a product category — what are you looking for?",
          quickReplies: ['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'],
          newState: { stage: 'category' },
        };
      }

      const defaults = CATEGORY_BUDGET_DEFAULTS[category];
      return {
        text: `Great choice! ${getCategoryLabel(category)} it is. 🎯\n\nWhat's your budget? You can say things like:\n• "Under ₹30,000"\n• "₹20K to ₹40K"\n• "Around ₹50,000"\n• "Budget / Mid-range / Premium / Flagship"`,
        quickReplies:
          category === 'mobile'
            ? ['Under ₹20K', '₹20K–₹50K', '₹50K–₹1L', 'Above ₹1L']
            : category === 'laptop'
            ? ['Under ₹60K', '₹60K–₹90K', '₹90K–₹1.5L', 'Above ₹1.5L']
            : category === 'tablet'
            ? ['Under ₹80K', '₹80K–₹1.2L', 'Above ₹1.2L']
            : category === 'headphone'
            ? ['Under ₹10K', '₹10K–₹30K', 'Above ₹30K']
            : ['Under ₹8K', '₹8K–₹20K', 'Above ₹20K'],
        newState: { stage: 'budget', category, budgetMin: defaults.min, budgetMax: defaults.max },
      };
    }

    case 'budget': {
      const parsed = parseBudget(trimmed) as { min?: number; max?: number; segment?: string } | null;

      if (!parsed) {
        return {
          text: "I couldn't understand the budget. Could you please try again? For example: \"Under ₹30,000\" or \"₹20K to ₹50K\".",
          quickReplies: ['Under ₹20K', '₹20K–₹50K', '₹50K–₹1L', 'Budget', 'Mid-range', 'Premium'],
          newState: state,
        };
      }

      let budgetMin: number | undefined;
      let budgetMax: number | undefined;

      if ('segment' in parsed && parsed.segment) {
        const range = getBudgetRangeForSegment(state.category!, parsed.segment);
        budgetMin = range.min;
        budgetMax = range.max;
      } else {
        budgetMin = (parsed as { min?: number }).min;
        budgetMax = (parsed as { max?: number }).max;
      }

      const brands = await fetchBrandsByCategory(state.category!);
      const brandReplies = getBrandQuickReplies(brands);

      const budgetText = budgetMin !== undefined && budgetMax !== undefined
        ? `between ${formatPrice(budgetMin)} and ${formatPrice(budgetMax)}`
        : budgetMax !== undefined
        ? `under ${formatPrice(budgetMax)}`
        : budgetMin !== undefined
        ? `above ${formatPrice(budgetMin)}`
        : 'any budget';

      return {
        text: `Perfect! Budget set to ${budgetText}.\n\nDo you have a preferred brand, or shall I show you the best options across all brands?`,
        quickReplies: brandReplies,
        newState: { ...state, stage: 'brand', budgetMin, budgetMax },
      };
    }

    case 'brand': {
      const brand = detectBrand(trimmed) ?? trimmed;

      const products = await fetchProducts({
        category: state.category!,
        budgetMin: state.budgetMin,
        budgetMax: state.budgetMax,
        brand: brand === 'any' ? undefined : brand,
      });

      if (products.length === 0) {
        return {
          text: `Hmm, I couldn't find any ${getCategoryLabel(state.category!)} matching those criteria. Let me broaden the search — would you like to adjust your budget or try a different brand?`,
          quickReplies: ['Change Budget', 'Any Brand', 'Start Over'],
          newState: { ...state, stage: 'results' },
        };
      }

      const brandLabel = brand === 'any' ? 'all brands' : brand;
      const budgetText = state.budgetMax && state.budgetMin !== undefined
        ? `between ${formatPrice(state.budgetMin)} and ${formatPrice(state.budgetMax)}`
        : state.budgetMax
        ? `under ${formatPrice(state.budgetMax)}`
        : state.budgetMin
        ? `above ${formatPrice(state.budgetMin)}`
        : '';

      return {
        text: `Here are my top ${getCategoryLabel(state.category!)} recommendations for you ${budgetText ? `(${budgetText})` : ''} from ${brandLabel}! 🌟\n\nTap "Buy Now" on any card to proceed to the purchase page.`,
        products,
        quickReplies: ['Show More Options', 'Change Budget', 'Different Category', 'Start Over'],
        newState: { ...state, stage: 'results' },
      };
    }

    case 'results':
    case 'refine': {
      const lower = trimmed.toLowerCase();

      if (lower.includes('start over') || lower.includes('restart') || lower.includes('reset') || lower.includes('new search')) {
        return {
          text: "Sure! Let's start fresh. What kind of product are you looking for today?",
          quickReplies: ['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'],
          newState: { stage: 'category' },
        };
      }

      if (lower.includes('different category') || lower.includes('something else') || lower.includes('other product')) {
        return {
          text: 'Of course! Which category would you like to explore?',
          quickReplies: ['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'],
          newState: { stage: 'category' },
        };
      }

      if (lower.includes('change budget') || lower.includes('different budget') || lower.includes('adjust budget')) {
        return {
          text: `Got it! What budget would you like to set for ${getCategoryLabel(state.category!)}?`,
          quickReplies: ['Under ₹20K', '₹20K–₹50K', '₹50K–₹1L', 'Above ₹1L', 'Budget', 'Premium'],
          newState: { ...state, stage: 'budget' },
        };
      }

      if (lower.includes('more') || lower.includes('show more') || lower.includes('other options')) {
        const products = await fetchProducts({
          category: state.category!,
          budgetMin: state.budgetMin,
          budgetMax: state.budgetMax,
          brand: state.brand,
        });

        if (products.length === 0) {
          return {
            text: "I've shown all available products for your criteria. Would you like to adjust the filters?",
            quickReplies: ['Change Budget', 'Any Brand', 'Different Category'],
            newState: { ...state, stage: 'refine' },
          };
        }

        return {
          text: `Here are more great options for you! 🔍`,
          products,
          quickReplies: ['Change Budget', 'Different Category', 'Start Over'],
          newState: { ...state, stage: 'refine' },
        };
      }

      const newCategory = detectCategory(trimmed);
      if (newCategory) {
        const defaults = CATEGORY_BUDGET_DEFAULTS[newCategory];
        return {
          text: `Switching to ${getCategoryLabel(newCategory)}! What's your budget for this?`,
          quickReplies:
            newCategory === 'mobile'
              ? ['Under ₹20K', '₹20K–₹50K', '₹50K–₹1L', 'Above ₹1L']
              : ['Budget', 'Mid-range', 'Premium', 'Flagship'],
          newState: { stage: 'budget', category: newCategory, budgetMin: defaults.min, budgetMax: defaults.max },
        };
      }

      const newBrand = detectBrand(trimmed);
      if (newBrand) {
        const products = await fetchProducts({
          category: state.category!,
          budgetMin: state.budgetMin,
          budgetMax: state.budgetMax,
          brand: newBrand === 'any' ? undefined : newBrand,
        });

        return {
          text: products.length > 0
            ? `Here are the best ${newBrand === 'any' ? '' : newBrand + ' '}${getCategoryLabel(state.category!)} for you!`
            : `No products found for ${newBrand} in this range. Try another brand?`,
          products: products.length > 0 ? products : undefined,
          quickReplies: ['Show More Options', 'Change Budget', 'Different Category', 'Start Over'],
          newState: { ...state, brand: newBrand === 'any' ? undefined : newBrand, stage: 'results' },
        };
      }

      return {
        text: "I'm here to help! You can:\n• Ask to see more options\n• Change your budget\n• Switch to a different category\n• Search for a specific brand\n\nWhat would you like to do?",
        quickReplies: ['Show More Options', 'Change Budget', 'Different Category', 'Start Over'],
        newState: { ...state, stage: 'refine' },
      };
    }

    default:
      return {
        text: "Let's start fresh! What product are you looking for today?",
        quickReplies: ['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'],
        newState: { stage: 'category' },
      };
  }
}

export function getWelcomeMessage(): BotResponse {
  return {
    text: "👋 Hi there! I'm your AI Product Advisor, powered by conversational intelligence.\n\nI can help you find the perfect tech product tailored to your needs and budget. Let's get started!\n\nWhat type of product are you looking for today?",
    quickReplies: ['Mobiles', 'Laptops', 'Tablets', 'Headphones', 'Earphones'],
    newState: { stage: 'category' },
  };
}
