import { cn } from "@/lib/utils";

export function Table({ className, ...props }) {
  return (
    <div className="overflow-x-auto -mx-4 md:mx-0">
      <div className="inline-block min-w-full align-middle">
        <table className={cn("min-w-full text-left text-sm", className)} {...props} />
      </div>
    </div>
  );
}

export function THead(props) {
  return <thead className="border-b-2 border-border bg-muted text-xs font-semibold uppercase tracking-wide text-neutral" {...props} />;
}

export function TBody(props) {
  return <tbody className="divide-y divide-border bg-card" {...props} />;
}

export function TR({ className, ...props }) {
  return <tr className={cn("align-top hover:bg-muted transition-colors", className)} {...props} />;
}

export function TH({ className, ...props }) {
  return <th className={cn("px-3 md:px-4 py-3 font-semibold text-left", className)} {...props} />;
}

export function TD({ className, ...props }) {
  return <td className={cn("px-3 md:px-4 py-3 text-foreground", className)} {...props} />;
}

