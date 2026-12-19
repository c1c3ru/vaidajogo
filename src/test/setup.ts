import '@testing-library/jest-dom';
import { expect, afterEach, vi } from 'vitest';
import { cleanup } from '@testing-library/react';
import i18n from '@/i18n/config';

// Os testes asseguram os textos em português, então o idioma é fixado
// independentemente do que o ambiente de teste reporte como idioma do navegador.
i18n.changeLanguage('pt-BR');

// happy-dom >=21 rejects Animation.finished with AbortError on cancel(), which
// framer-motion triggers on unmount without awaiting; swallow only that case.
process.on('unhandledRejection', (reason) => {
    if (reason instanceof Error && reason.name === 'AbortError') {
        return;
    }
    throw reason;
});

// Cleanup após cada teste
afterEach(() => {
    cleanup();
});

// Mock do localStorage
const localStorageMock = {
    getItem: vi.fn(),
    setItem: vi.fn(),
    removeItem: vi.fn(),
    clear: vi.fn(),
};

Object.defineProperty(global, 'localStorage', {
    writable: true,
    configurable: true,
    value: localStorageMock as unknown as Storage,
});

// Mock do matchMedia
Object.defineProperty(window, 'matchMedia', {
    writable: true,
    value: vi.fn().mockImplementation(query => ({
        matches: false,
        media: query,
        onchange: null,
        addListener: vi.fn(),
        removeListener: vi.fn(),
        addEventListener: vi.fn(),
        removeEventListener: vi.fn(),
        dispatchEvent: vi.fn(),
    })),
});
