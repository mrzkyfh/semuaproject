"use client";

import { create } from "zustand";
import { persist, createJSONStorage } from "zustand/middleware";

export const useCartStore = create(
  persist(
    (set, get) => ({
      items: [],
      addItem: (product) =>
        set((state) => {
          const existing = state.items.find((item) => item.id === product.id);
          if (existing) {
            if (existing.qty >= (product.stok || 999)) {
              return { items: state.items };
            }
            return {
              items: state.items.map((item) =>
                item.id === product.id ? { ...item, qty: item.qty + 1 } : item
              ),
            };
          }
          if ((product.stok || 999) <= 0) return { items: state.items };
          return { items: [...state.items, { ...product, qty: 1 }] };
        }),
      increment: (id) =>
        set((state) => ({
          items: state.items.map((item) => {
            if (item.id === id) {
              if (item.qty >= (item.stok || 999)) return item;
              return { ...item, qty: item.qty + 1 };
            }
            return item;
          }),
        })),
      decrement: (id) =>
        set((state) => ({
          items: state.items
            .map((item) => (item.id === id ? { ...item, qty: item.qty - 1 } : item))
            .filter((item) => item.qty > 0),
        })),
      removeItem: (id) =>
        set((state) => ({ items: state.items.filter((item) => item.id !== id) })),
      clear: () => set({ items: [] }),
      subtotal: () => get().items.reduce((sum, item) => sum + item.harga * item.qty, 0),
    }),
    {
      name: "kasirpos-cart",
      storage: createJSONStorage(() => sessionStorage),
    }
  )
);
