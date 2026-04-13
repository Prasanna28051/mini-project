import { supabase } from './supabase';
import type { Product, ProductCategory } from '../types';

interface ProductFilter {
  category: ProductCategory;
  budgetMin?: number;
  budgetMax?: number;
  brand?: string;
}

export async function fetchProducts(filter: ProductFilter): Promise<Product[]> {
  let query = supabase
    .from('products')
    .select('*')
    .eq('category', filter.category)
    .order('rating', { ascending: false });

  if (filter.budgetMin !== undefined) {
    query = query.gte('price', filter.budgetMin);
  }
  if (filter.budgetMax !== undefined) {
    query = query.lte('price', filter.budgetMax);
  }
  if (filter.brand && filter.brand.toLowerCase() !== 'any') {
    query = query.ilike('brand', `%${filter.brand}%`);
  }

  const { data, error } = await query.limit(4);

  if (error) {
    console.error('Error fetching products:', error);
    return [];
  }

  return (data as Product[]) ?? [];
}

export async function fetchBrandsByCategory(category: ProductCategory): Promise<string[]> {
  const { data, error } = await supabase
    .from('products')
    .select('brand')
    .eq('category', category)
    .order('brand');

  if (error || !data) return [];

  const unique = [...new Set(data.map((d) => d.brand as string))];
  return unique;
}
