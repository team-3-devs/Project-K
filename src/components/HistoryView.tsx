import React, { useMemo, useRef, useState } from 'react';
import { HistoryEntry, HistoryGroup } from '../types';

interface HistoryViewProps {
  entries: HistoryEntry[];
  onDeleteEntry: (id: string) => void;
  onReplayCommand: (command: string) => void;
}

interface SwipeableCardProps {
  entry: HistoryEntry;
  showPeekHint: boolean;
  onDelete: (id: string) => void;
  onReplay: (command: string) => void;
}

const SwipeableHistoryCard: React.FC<SwipeableCardProps> = ({
  entry,
  showPeekHint,
  onDelete,
  onReplay,
}) => {
  const [offsetX, setOffsetX] = useState(0);
  const [dragging, setDragging] = useState(false);
  const startXRef = useRef<number | null>(null);

  const handlePointerDown = (e: React.PointerEvent) => {
    startXRef.current = e.clientX;
    setDragging(true);
  };

  const handlePointerMove = (e: React.PointerEvent) => {
    if (!dragging || startXRef.current === null) return;
    const delta = e.clientX - startXRef.current;
    if (delta < 0) {
      setOffsetX(Math.max(-96, delta));
    } else {
      setOffsetX(0);
    }
  };

  const handlePointerEnd = () => {
    if (!dragging) return;
    setDragging(false);
    startXRef.current = null;
    if (offsetX <= -72) {
      onDelete(entry.id);
    } else {
      setOffsetX(0);
    }
  };

  return (
    <div className="relative rounded-xl overflow-hidden bg-light-error-container dark:bg-dark-error-container group">
      <div
        className="absolute inset-y-0 right-0 px-5 flex items-center justify-center text-light-on-error-container dark:text-dark-on-error-container"
        aria-hidden="true"
      >
        <span className="material-symbols-rounded text-[22px]">delete_outline</span>
      </div>

      <article
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={handlePointerEnd}
        onPointerCancel={handlePointerEnd}
        style={{
          transform: `translateX(${offsetX}px)`,
          transition: dragging ? 'none' : 'transform 180ms cubic-bezier(0.2, 0, 0, 1)',
        }}
        className={`relative rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-4 flex items-start gap-3 ${
          showPeekHint ? 'touch-pan-y' : 'touch-pan-y'
        }`}
      >
        <div className="w-9 h-9 shrink-0 rounded-md bg-light-primary-container dark:bg-dark-primary-container flex items-center justify-center text-light-primary dark:text-dark-primary mt-0.5">
          <span className="material-symbols-rounded text-[18px]" aria-hidden="true">
            {entry.icon}
          </span>
        </div>

        <div className="flex-1 min-w-0 flex flex-col gap-1">
          <header className="flex items-center justify-between gap-2">
            <button
              type="button"
              onClick={() => onReplay(entry.command)}
              title="Run command again"
              className="text-left font-title text-title-md text-light-on-surface dark:text-dark-on-surface hover:text-light-primary dark:hover:text-dark-primary transition-colors truncate"
            >
              {entry.command}
            </button>
            <div className="flex items-center gap-1.5 shrink-0">
              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                {entry.timestamp}
              </span>
              <button
                type="button"
                onClick={() => onDelete(entry.id)}
                aria-label={`Delete "${entry.command}" from history`}
                className="inline-flex items-center justify-center w-7 h-7 rounded-full text-light-on-surface-variant dark:text-dark-on-surface-variant opacity-0 group-hover:opacity-100 focus-visible:opacity-100 hover:bg-light-error-container hover:text-light-on-error-container dark:hover:bg-dark-error-container dark:hover:text-dark-on-error-container transition-all duration-state-change"
              >
                <span className="material-symbols-rounded text-[16px]" aria-hidden="true">
                  delete_outline
                </span>
              </button>
            </div>
          </header>
          <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant text-pretty">
            {entry.reply}
          </p>
        </div>
      </article>
    </div>
  );
};

export const HistoryView: React.FC<HistoryViewProps> = ({
  entries,
  onDeleteEntry,
  onReplayCommand,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [previewEmpty, setPreviewEmpty] = useState(false);

  const filteredEntries = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return entries;
    return entries.filter(
      (item) =>
        item.command.toLowerCase().includes(q) ||
        item.reply.toLowerCase().includes(q)
    );
  }, [entries, searchQuery]);

  const grouped = useMemo(() => {
    const order: HistoryGroup[] = ['Today', 'Yesterday', 'Earlier'];
    return order
      .map((groupName) => ({
        groupName,
        items: filteredEntries.filter((e) => e.group === groupName),
      }))
      .filter((g) => g.items.length > 0);
  }, [filteredEntries]);

  const isShowingEmpty = previewEmpty || grouped.length === 0;

  return (
    <div className="flex-1 flex flex-col pb-24 lg:pb-6">
      <header className="px-6 pt-8 pb-4 flex items-center justify-between gap-2">
        <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface">
          History
        </h1>
        <button
          type="button"
          onClick={() => setPreviewEmpty((v) => !v)}
          className="px-3 py-1.5 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant shadow-sm dark:shadow-none hover:text-light-on-surface dark:hover:text-dark-on-surface transition-colors whitespace-nowrap"
        >
          {previewEmpty ? 'Show list' : 'Empty state'}
        </button>
      </header>

      <main className="px-6 flex flex-col gap-6 flex-1">
        <label className="w-full flex items-center gap-3 min-h-12 px-4 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none focus-within:ring-2 focus-within:ring-accent-start/40">
          <span
            className="material-symbols-rounded text-[20px] text-light-on-surface-variant dark:text-dark-on-surface-variant"
            aria-hidden="true"
          >
            search
          </span>
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search past commands"
            aria-label="Search past commands"
            className="w-full bg-transparent border-none p-0 text-body-md text-light-on-surface dark:text-dark-on-surface placeholder:text-light-on-surface-variant dark:placeholder:text-dark-on-surface-variant focus:outline-none focus:ring-0"
          />
        </label>

        {!isShowingEmpty ? (
          <div className="flex flex-col gap-6">
            {grouped.map(({ groupName, items }, groupIndex) => (
              <section key={groupName} className="flex flex-col gap-3">
                <h2 className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                  {groupName}
                </h2>
                {items.map((entry, idx) => (
                  <SwipeableHistoryCard
                    key={entry.id}
                    entry={entry}
                    showPeekHint={groupIndex === 0 && idx === 0}
                    onDelete={onDeleteEntry}
                    onReplay={onReplayCommand}
                  />
                ))}
              </section>
            ))}
          </div>
        ) : (
          <section className="flex-1 flex flex-col items-center justify-center text-center gap-4 py-12">
            <div className="w-16 h-16 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 flex items-center justify-center text-light-on-surface-variant dark:text-dark-on-surface-variant">
              <span className="material-symbols-rounded text-[28px]" aria-hidden="true">
                history
              </span>
            </div>
            <div className="flex flex-col gap-1.5 max-w-xs">
              <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
                {searchQuery.trim() ? 'No matching commands' : 'Nothing here yet'}
              </h2>
              <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant text-pretty">
                {searchQuery.trim()
                  ? `No commands matched "${searchQuery.trim()}". Try another search term.`
                  : 'Your voice commands and assistant replies will show up here for easy reference.'}
              </p>
            </div>
          </section>
        )}
      </main>
    </div>
  );
};
