---
layout: default
title: PortLans Turbulenz
description: Base de conhecimento para ports de jogos Android da família Turbulenz em portáteis Linux ARM64.
readme: true
---

<section class="hero" id="inicio">
  <p class="eyebrow">Base de conhecimento · família Turbulenz (Android nativo)</p>
  <h1>PortLans<span>Turbulenz</span></h1>
  <p class="lede">Como fazer um jogo Android nativo da família <strong>Turbulenz</strong> rodar em <strong>RG35XX</strong>, <strong>R36S</strong> e outros portáteis Linux ARM64 — documentado a partir de um port real, com matriz honesta de compatibilidade.</p>
  <div class="actions">
    <a class="btn btn-primary" href="{{ site.baseurl }}/#comece-por-aqui">Ler a base <span aria-hidden="true">↗</span></a>
    <a class="btn btn-ghost" href="{{ site.github.repository_url }}/blob/main/docs/11-tutorial-passo-a-passo.md">Tutorial passo a passo</a>
  </div>
  <p class="hero-meta">ARM64 · loader Bionic/JNI · SDL2/GLES2 · OpenAL · glibc 2.17</p>
</section>

<div class="doc-header">README completo</div>

{% include_relative README.md %}

<section class="section" id="mais">
  <div class="section-head"><span class="idx">→</span><h2>Mais no GitHub</h2></div>
  <div class="links">
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/11-tutorial-passo-a-passo.md"><span>Tutorial completo — do APK ao pacote</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/13-causas-de-crash-e-tela-preta.md"><span>Crash, tela preta e sem som — diagnóstico</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/07-audio-por-sistema.md"><span>Áudio por sistema — Knulli × ArkOS</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/issues"><span>Relatar um problema ou compatibilidade</span><span class="arrow">↗</span></a>
    <a class="link-item" href="https://github.com/yuki-bits"><span>Outros projetos PortLans</span><span class="arrow">↗</span></a>
  </div>
</section>
