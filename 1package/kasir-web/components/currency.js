"use client";

import { useEffect, useState } from "react";

export function Currency({ value, className, style }) {
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
  }, []);

  if (!mounted) {
    return <span className={className} style={style}>Rp ...</span>;
  }

  const formatted = new Intl.NumberFormat("id-ID", {
    style: "currency",
    currency: "IDR",
    maximumFractionDigits: 0,
  }).format(value);

  return <span className={className} style={style}>{formatted}</span>;
}
