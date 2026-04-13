import { Star, ShoppingCart, Cpu, HardDrive, Zap } from 'lucide-react';
import type { Product } from '../types';

interface ProductCardProps {
  product: Product;
}

function formatPrice(price: number): string {
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 0,
  }).format(price);
}

function getSpecHighlights(product: Product): string[] {
  const s = product.specs;
  const highlights: string[] = [];

  if (s.processor) highlights.push(String(s.processor));
  if (s.ram) highlights.push(String(s.ram) + (s.storage ? ` / ${s.storage}` : ''));
  if (s.battery && product.category !== 'laptop') highlights.push(String(s.battery));
  if (s.display) highlights.push(String(s.display));
  if (s.anc === true) highlights.push('Active Noise Cancellation');
  if (s.waterproof) highlights.push(String(s.waterproof));

  return highlights.slice(0, 3);
}

function getCategoryBadgeColor(segment: string): string {
  const colors: Record<string, string> = {
    budget: 'bg-emerald-100 text-emerald-700',
    'mid-range': 'bg-blue-100 text-blue-700',
    premium: 'bg-amber-100 text-amber-700',
    flagship: 'bg-rose-100 text-rose-700',
  };
  return colors[segment] ?? 'bg-gray-100 text-gray-700';
}

export function ProductCard({ product }: ProductCardProps) {
  const specHighlights = getSpecHighlights(product);
  const badgeColor = getCategoryBadgeColor(product.segment);

  const handleBuyNow = () => {
    const params = new URLSearchParams({
      name: product.name,
      brand: product.brand,
      price: product.price.toString(),
    });
    window.open(`/buy.html?${params.toString()}`, '_blank');
  };

  return (
    <div className="product-card bg-white rounded-2xl overflow-hidden shadow-md border border-gray-100 hover:shadow-xl transition-all duration-300 hover:-translate-y-1 flex flex-col w-full max-w-[220px]">
      <div className="relative overflow-hidden h-40 bg-gradient-to-br from-gray-50 to-gray-100">
        <img
          src={product.image_url}
          alt={product.name}
          className="w-full h-full object-cover transition-transform duration-500 hover:scale-105"
          onError={(e) => {
            (e.target as HTMLImageElement).src =
              'https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400';
          }}
        />
        <div className={`absolute top-2 left-2 text-xs font-semibold px-2 py-0.5 rounded-full ${badgeColor} capitalize`}>
          {product.segment}
        </div>
        <div className="absolute top-2 right-2 bg-white/90 backdrop-blur-sm rounded-full px-2 py-0.5 flex items-center gap-0.5">
          <Star className="w-3 h-3 fill-amber-400 text-amber-400" />
          <span className="text-xs font-bold text-gray-700">{product.rating}</span>
        </div>
      </div>

      <div className="p-3 flex flex-col flex-1 gap-2">
        <div>
          <p className="text-xs font-medium text-blue-600 uppercase tracking-wide">{product.brand}</p>
          <h3 className="text-sm font-bold text-gray-900 leading-tight mt-0.5 line-clamp-2">{product.name}</h3>
        </div>

        <p className="text-xs text-gray-500 leading-relaxed line-clamp-2">{product.description}</p>

        {specHighlights.length > 0 && (
          <ul className="space-y-0.5">
            {specHighlights.map((spec, i) => (
              <li key={i} className="flex items-start gap-1 text-xs text-gray-600">
                {i === 0 ? <Cpu className="w-3 h-3 mt-0.5 text-blue-400 shrink-0" /> :
                 i === 1 ? <HardDrive className="w-3 h-3 mt-0.5 text-blue-400 shrink-0" /> :
                 <Zap className="w-3 h-3 mt-0.5 text-blue-400 shrink-0" />}
                <span className="line-clamp-1">{spec}</span>
              </li>
            ))}
          </ul>
        )}

        <div className="mt-auto pt-2 border-t border-gray-50">
          <p className="text-base font-black text-gray-900 mb-2">{formatPrice(product.price)}</p>
          <button
            onClick={handleBuyNow}
            className="w-full flex items-center justify-center gap-1.5 bg-blue-600 hover:bg-blue-700 active:bg-blue-800 text-white text-xs font-semibold py-2 rounded-xl transition-colors duration-200"
          >
            <ShoppingCart className="w-3.5 h-3.5" />
            Buy Now
          </button>
        </div>
      </div>
    </div>
  );
}
