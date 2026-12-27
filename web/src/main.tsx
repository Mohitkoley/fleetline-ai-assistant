import { StrictMode, useState } from "react";
import type { FormEvent } from "react";
import { createRoot } from "react-dom/client";
import { AiConnect } from "@tensorpass/aiconnect";
import { AiConnectProvider, useAiConnect, useAiChat } from "@tensorpass/aiconnect-react";
import "@tensorpass/aiconnect-react/styles.css";
import { TRIPS, selectedTrip, fleetTools, type Trip } from "./fleet";
import "./styles.css";

const siteKey = import.meta.env.VITE_TENSORPASS_SITE_KEY?.trim();
const client = new AiConnect({ ...(siteKey ? {siteKey} : {}), signInCallback: "/callback.html" });
const SYSTEM = "You are Fleetline, a fictional fleet operations assistant. For every trip-specific question call get_trip_status for the relevant trip ID first. Answer only from the returned data. State that the data are fictional snapshots, never live. If a trip is not found, ask for its ID. Never suggest you can modify a trip or contact a driver. Keep answers concise.";
function Status({ trip }: {trip: Trip}) {
  return <span className={"status " + (trip.status === "Delayed" ? "delayed" : trip.status === "Completed" ? "completed" : "moving")}><i/>{trip.status}</span>;
}
// Render the model's limited Markdown emphasis as escaped React text, not HTML.
function Answer({ text }: {text: string}) {
  return <p>{text.split(/(\*\*[^*\n]+\*\*)/g).map((part,i)=>part.startsWith("**") && part.endsWith("**") ? <strong key={i}>{part.slice(2,-2)}</strong> : part)}</p>;
}
function toolResult(result: string | null) {
  if (result === null) return "Waiting…";
  try { return JSON.stringify(JSON.parse(result),null,2); } catch { return result; }
}
function App() {
  const [trip, setTrip] = useState(() => selectedTrip(new URL(window.location.href)));
  const [question, setQuestion] = useState("");
  const { state, openPicker, client: ai } = useAiConnect();
  const { turns, send, busy, error, answering, free } = useAiChat({ system: SYSTEM, tools: fleetTools });
  // A restored empty placeholder can precede its completed matching turn.
  // Drop only that placeholder; keep genuine repeated questions and failures.
  const visibleTurns = turns.filter((t,i)=>!(!t.answer && !t.tools.length && !t.failed && !t.stopped && !t.blocked && !t.attachments?.length && turns[i+1]?.question === t.question && (turns[i+1].answer || turns[i+1].tools.length)));
  const submit = (e: FormEvent) => {
    e.preventDefault();
    const q = question.trim();
    if (!q || busy || !answering) return;
    setQuestion("");
    void send(`Selected trip: ${trip.id}. ${q}`);
  };
  function pick(t: Trip) {
    setTrip(t);
    const url = new URL(window.location.href);
    url.searchParams.set("trip", t.id);
    window.history.replaceState(null, "", url);
  }
  return <div className="shell">
    <header><div className="brand"><div className="mark">↗</div><div>fleetline<span>OPERATIONS LAB</span></div></div><div className="preview-tag"><span/> DEMO SNAPSHOT</div></header>
    <main>
      <section className="intro"><div className="eyebrow">01 / FLEET OVERVIEW</div><h1>Every mile,<br/><em>in context.</em></h1><p>Explore fictional trips, check their latest status, and ask your own AI for a clear explanation.</p></section>
      <div className="metrics"><div><span>TRIPS</span><b>03</b></div><div><span>IN TRANSIT</span><b>01</b></div><div><span>NEEDS REVIEW</span><b className="amber">01</b></div></div>
      <div className="layout">
      <section className="panel trips"><div className="section-title"><h2>Trip manifest</h2><span>3 records</span></div><div className="trip-list">{TRIPS.map(t=><button type="button" key={t.id} className={"trip "+(t.id===trip.id?"selected":"")} aria-pressed={t.id===trip.id} onClick={()=>pick(t)}><div className="trip-top"><strong>{t.id}</strong><Status trip={t}/></div><div className="route">{t.origin} <span>→</span> {t.destination}</div><div className="trip-bottom">{t.etaMinutes ? `${t.etaMinutes} min ETA` : "Arrived"} <span>›</span></div></button>)}</div></section>
      <section className="panel detail"><div className="section-title"><h2>{trip.id} snapshot</h2><Status trip={trip}/></div><div className="route-track"><span>{trip.origin}</span><div className="line"><i/> <i/></div><span>{trip.destination}</span></div><div className="metrics mini"><div><span>REMAINING</span><b>{trip.etaMinutes}<small> min</small></b></div><div><span>DISTANCE</span><b>{trip.distanceKm}<small> km</small></b></div></div><div className="note"><strong>Latest checkpoint</strong><p>{trip.note}</p></div><p className="muted">Static demo data • no location or personal information</p></section>
      </div>
      <section className="panel assistant"><div className="section-title"><div><div className="eyebrow">02 / AI CONNECT</div><h2>Ask about a trip</h2></div><span className="ai-tag">✦ YOUR AI</span></div>
      <p className="muted">Powered by TensorPass AI Connect. Answers use TensorPass free AI or your own connected provider; the app exposes one read-only tool.</p>
      {state.status==="connected" ? <div className="connect"><span>Connected: {state.providerName}{state.model ? ` · ${state.model}` : ""}</span><button className="secondary" onClick={()=>ai.disconnect()}>Disconnect</button></div> : <div className="connection-card"><div><strong>{answering ? "Try AI for free" : "Connect your AI"}</strong><p>{answering ? (free?.left == null ? "Try up to three free answers on this site without signing in." : `${free.left} free answer${free.left === 1 ? "" : "s"} left on this site.`) : "Open your AI Wallet or an available sign-in option to enable chat."}</p></div><button className="primary" onClick={openPicker}>Connect AI ↗</button></div>}
      {!siteKey && <p className="muted config">Local wallet mode. A registered site key is needed for hosted TensorPass sign-in and free answers.</p>}
      {free && <p className="muted config">Free mode sends a hashed device fingerprint, questions and relevant fictional tool data to TensorPass and free AI providers. Do not enter personal or confidential information. <a href="https://tensorpass.app/docs/security" target="_blank" rel="noreferrer">How AI Connect handles data</a>.</p>}
      <div className="questions">{["What is the ETA?", "Why is this trip delayed?", "Summarize the latest checkpoint."].map(q=><button key={q} className="chip" onClick={()=>setQuestion(q)}>{q}</button>)}</div>
      <div className="chat" aria-live="polite">{visibleTurns.map((t,i)=><article className="turn" key={i}><div className="question">{t.question}</div>{t.tools.map(({call,result})=><details key={call.id}><summary>Tool: {call.name}</summary><pre style={{whiteSpace:"pre-wrap",overflowWrap:"anywhere"}}>{JSON.stringify(call.arguments,null,2)}{"\n"}{toolResult(result)}</pre></details>)}<Answer text={t.answer || (busy && i===visibleTurns.length-1 ? "Thinking…" : "")} /></article>)}</div>
      {error && <p className="error" role="alert">{error}</p>}
      <form onSubmit={submit}><label htmlFor="question">Ask about {trip.id}</label><div className="composer"><input id="question" value={question} onChange={e=>setQuestion(e.target.value)} placeholder="e.g. What is the latest ETA?" maxLength={500}/><button className="primary" type="submit" disabled={!answering||busy||!question.trim()}>{busy?"Working…":"Ask ↗"}</button></div></form></section>
      <footer>FLEETLINE · Independent demonstration · No production data · No affiliation with TensorPass</footer>
    </main>
  </div>
}
createRoot(document.getElementById("root")!).render(<StrictMode><AiConnectProvider client={client}><App/></AiConnectProvider></StrictMode>);
