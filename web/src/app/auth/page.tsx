"use client";

import React, { useState } from "react";
import { useRouter } from "next/navigation";
import { supabase } from "@/lib/supabase";

export default function AuthPage() {
  const router = useRouter();
  const [mode, setMode] = useState<"login" | "register">("login");
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [msg, setMsg] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setMsg(null);
    if (mode === "login") {
      const { error } = await supabase.auth.signInWithPassword({ email, password });
      if (error) setMsg(error.message);
      else router.push("/account");
    } else {
      const { error } = await supabase.auth.signUp({
        email,
        password,
        options: { data: { full_name: fullName } },
      });
      if (error) setMsg(error.message);
      else setMsg("Account created! Check your email for verification.");
    }
  };

  return (
    <div className="mx-auto max-w-md px-4 py-14">
      <div className="rounded-2xl border border-nexora-border bg-nexora-card p-6 space-y-5">
        <h1 className="font-display text-2xl font-bold">
          {mode === "login" ? "Sign In to NEXORA" : "Create Gamer Account"}
        </h1>
        <form onSubmit={handleSubmit} className="space-y-3">
          {mode === "register" && (
            <input
              required
              value={fullName}
              onChange={(e) => setFullName(e.target.value)}
              placeholder="Gamer Tag / Full Name"
              className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
            />
          )}
          <input
            type="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="Email"
            className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
          <input
            type="password"
            required
            minLength={8}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Password (min 8 chars)"
            className="w-full rounded-xl border border-nexora-border bg-nexora-bg px-3.5 py-2.5 text-sm"
          />
          <button type="submit" className="w-full rounded-xl bg-nexora-lime py-3 font-display text-sm font-bold text-nexora-bg">
            {mode === "login" ? "Sign In" : "Create Account"}
          </button>
        </form>
        {msg && <p className="text-xs text-nexora-lime">{msg}</p>}
        <button
          type="button"
          onClick={() => setMode(mode === "login" ? "register" : "login")}
          className="text-xs text-nexora-muted hover:text-white"
        >
          {mode === "login" ? "New to Nexora? Create an account" : "Already registered? Sign in"}
        </button>
      </div>
    </div>
  );
}
