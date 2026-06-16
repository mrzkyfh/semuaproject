import { forwardRef } from "react";
import { cn } from "@/lib/utils";

const variants = {
  default: "bg-primary text-primary-foreground hover:bg-foreground active:bg-foreground/90 shadow-sm",
  secondary: "bg-secondary text-secondary-foreground hover:bg-tertiary active:bg-tertiary/90 shadow-sm",
  outline: "border-2 border-border bg-card hover:bg-muted active:bg-accent text-foreground",
  ghost: "hover:bg-muted active:bg-accent text-foreground",
  destructive: "bg-destructive text-destructive-foreground hover:bg-red-700 active:bg-red-800 shadow-sm",
};

const sizes = {
  default: "h-11 px-4 py-2 text-sm",
  sm: "h-9 px-3 text-xs",
  lg: "h-12 px-6 text-base",
  icon: "h-11 w-11",
};

export const Button = forwardRef(function Button(
  { className, variant = "default", size = "default", ...props },
  ref,
) {
  return (
    <button
      ref={ref}
      className={cn(
        "inline-flex items-center justify-center gap-2 rounded-lg font-medium transition-all duration-200 focus-visible:ring-2 focus-visible:ring-neutral focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50 touch-manipulation",
        variants[variant],
        sizes[size],
        className,
      )}
      {...props}
    />
  );
});

