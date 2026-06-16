/**
 * Message Formatter Component
 * Formats AI responses with proper markdown-like styling
 */

export function MessageFormatter({ content }) {
  // Parse and format the message content
  const formatMessage = (text) => {
    if (!text) return null;

    // Split by double newlines for paragraphs
    const paragraphs = text.split('\n\n');
    
    return paragraphs.map((para, pIndex) => {
      // Check if it's a list
      if (para.includes('\n•') || para.includes('\n-') || para.includes('\n1.')) {
        const lines = para.split('\n');
        const items = [];
        let currentText = '';
        
        lines.forEach((line, index) => {
          if (line.trim().match(/^[•\-\d+\.]/)) {
            if (currentText) {
              items.push(currentText);
              currentText = '';
            }
            items.push(line.trim());
          } else if (line.trim()) {
            currentText += (currentText ? ' ' : '') + line.trim();
          }
        });
        
        if (currentText) items.push(currentText);
        
        return (
          <div key={pIndex} style={{ marginBottom: '0.75rem' }}>
            {items.map((item, iIndex) => {
              if (item.match(/^[•\-]/)) {
                return (
                  <div key={iIndex} style={{ display: 'flex', gap: '0.5rem', marginBottom: '0.25rem' }}>
                    <span style={{ color: '#3b82f6', fontWeight: 'bold' }}>•</span>
                    <span>{formatInlineText(item.replace(/^[•\-]\s*/, ''))}</span>
                  </div>
                );
              } else if (item.match(/^\d+\./)) {
                const match = item.match(/^(\d+)\.\s*(.+)/);
                if (match) {
                  return (
                    <div key={iIndex} style={{ display: 'flex', gap: '0.5rem', marginBottom: '0.25rem' }}>
                      <span style={{ color: '#3b82f6', fontWeight: 'bold', minWidth: '1.5rem' }}>{match[1]}.</span>
                      <span>{formatInlineText(match[2])}</span>
                    </div>
                  );
                }
              }
              return <p key={iIndex} style={{ margin: '0.25rem 0' }}>{formatInlineText(item)}</p>;
            })}
          </div>
        );
      }
      
      // Check if it's a heading (starts with emoji or **TEXT**)
      if (para.match(/^[📊💡🔥📦🚀⚠️✅❌💰📈📉➡️🎯🐌]/)) {
        return (
          <h3 key={pIndex} style={{ 
            fontSize: '1rem', 
            fontWeight: '700', 
            margin: pIndex === 0 ? '0 0 0.5rem 0' : '0.75rem 0 0.5rem 0',
            display: 'flex',
            alignItems: 'center',
            gap: '0.5rem'
          }}>
            {formatInlineText(para)}
          </h3>
        );
      }
      
      // Regular paragraph
      return (
        <p key={pIndex} style={{ margin: '0 0 0.75rem 0' }}>
          {formatInlineText(para)}
        </p>
      );
    });
  };

  // Format inline text (bold, code, etc.)
  const formatInlineText = (text) => {
    const parts = [];
    let currentIndex = 0;
    
    // Match **bold**, `code`, and regular text
    const regex = /(\*\*[^*]+\*\*|`[^`]+`)/g;
    let match;
    
    while ((match = regex.exec(text)) !== null) {
      // Add text before match
      if (match.index > currentIndex) {
        parts.push(text.substring(currentIndex, match.index));
      }
      
      const matched = match[0];
      if (matched.startsWith('**') && matched.endsWith('**')) {
        // Bold text
        parts.push(
          <strong key={match.index}>
            {matched.slice(2, -2)}
          </strong>
        );
      } else if (matched.startsWith('`') && matched.endsWith('`')) {
        // Code text
        parts.push(
          <code key={match.index} style={{
            background: 'rgba(0, 0, 0, 0.05)',
            padding: '0.125rem 0.375rem',
            borderRadius: '4px',
            fontFamily: 'Monaco, Courier New, monospace',
            fontSize: '0.875em'
          }}>
            {matched.slice(1, -1)}
          </code>
        );
      }
      
      currentIndex = match.index + matched.length;
    }
    
    // Add remaining text
    if (currentIndex < text.length) {
      parts.push(text.substring(currentIndex));
    }
    
    return parts.length > 0 ? parts : text;
  };

  return (
    <div style={{ lineHeight: '1.6' }}>
      {formatMessage(content)}
    </div>
  );
}
