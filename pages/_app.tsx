import App, { type AppContext, type AppProps } from "next/app";

import "tachyons/css/tachyons.min.css";

export default function MyApp({ Component, pageProps }: AppProps) {
  return <Component {...pageProps} />;
}

// Render every page, including 404 and 500, per request so each gets a fresh CSP nonce.
MyApp.getInitialProps = (ctx: AppContext) => App.getInitialProps(ctx);
