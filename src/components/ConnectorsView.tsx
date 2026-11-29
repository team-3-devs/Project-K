import React from 'react';
import { ConnectorItem } from '../types';

interface ConnectorsViewProps {
  connectors: ConnectorItem[];
  onToggleConnector: (id: ConnectorItem['id']) => void;
  onBack: () => void;
}

export const ConnectorsView: React.FC<ConnectorsViewProps> = ({
  connectors,
  onToggleConnector,
  onBack,
}) => {
  return (
    <div className="flex-1 flex flex-col pb-12">
      <header className="px-6 pt-8 pb-6 flex items-center gap-3">
        <button
          type="button"
          onClick={onBack}
          aria-label="Go back"
          className="inline-flex items-center justify-center w-12 h-12 shrink-0 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 text-light-on-surface dark:text-dark-on-surface shadow-sm dark:shadow-none hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high transition-colors duration-state-change"
        >
          <span className="material-symbols-rounded text-[22px]" aria-hidden="true">
            arrow_back
          </span>
        </button>
        <div>
          <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface">
            Connectors
          </h1>
          <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
            Link the services you use every day
          </p>
        </div>
      </header>

      <main className="px-6 flex flex-col gap-4">
        {connectors.map((connector) => (
          <article
            key={connector.id}
            className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-5 flex flex-col gap-4"
          >
            <header className="flex items-center gap-3">
              <div
                className={`w-12 h-12 shrink-0 rounded-md flex items-center justify-center ${
                  connector.accentBg || connector.connected
                    ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-primary dark:text-dark-primary'
                    : 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface'
                }`}
              >
                <span className="material-symbols-rounded text-[24px]" aria-hidden="true">
                  {connector.icon}
                </span>
              </div>
              <div className="flex flex-col min-w-0">
                <div className="flex items-center gap-2 flex-wrap">
                  <h2 className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                    {connector.name}
                  </h2>
                  {connector.connected && (
                    <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container font-label text-label-sm">
                      <span className="w-1.5 h-1.5 rounded-full bg-success" aria-hidden="true" />
                      Connected
                    </span>
                  )}
                </div>
                <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant text-pretty">
                  {connector.connected && connector.accountLabel
                    ? connector.accountLabel
                    : connector.description}
                </p>
              </div>
            </header>
            <footer className="flex justify-end">
              <button
                type="button"
                onClick={() => onToggleConnector(connector.id)}
                className={`inline-flex items-center justify-center h-12 px-6 rounded-full font-label text-label-lg transition-colors duration-state-change whitespace-nowrap ${
                  connector.connected
                    ? 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface-variant dark:text-dark-on-surface-variant hover:text-light-error dark:hover:text-dark-error'
                    : 'bg-light-surface-container-high dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface hover:bg-light-primary-container dark:hover:bg-dark-primary-container hover:text-light-primary dark:hover:text-dark-primary'
                }`}
              >
                <span>{connector.connected ? 'Disconnect' : 'Connect'}</span>
              </button>
            </footer>
          </article>
        ))}

        <article className="rounded-xl bg-light-surface-container-low/60 dark:bg-dark-surface-container-low p-5 flex items-center gap-3 border border-dashed border-light-outline-variant dark:border-dark-outline-variant">
          <div className="w-12 h-12 shrink-0 rounded-md bg-light-surface-container dark:bg-dark-surface-container flex items-center justify-center text-light-on-surface-variant dark:text-dark-on-surface-variant">
            <span className="material-symbols-rounded text-[24px]" aria-hidden="true">
              extension
            </span>
          </div>
          <div className="flex flex-col">
            <h2 className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
              More coming soon
            </h2>
            <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
              Todoist, Splitwise, and WhatsApp are on the way.
            </p>
          </div>
        </article>
      </main>
    </div>
  );
};
