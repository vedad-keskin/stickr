import { Component, inject, signal } from '@angular/core';
import { DOCUMENT } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { Title } from '@angular/platform-browser';
import { copy, deletion, privacy, SUPPORT, type Language, type Page } from './content';

@Component({
  selector: 'app-public-page',
  imports: [RouterLink],
  template: `
    <a class="skip" [href]="href(page) + '#main'">{{ lang === 'bs' ? 'Preskoči na sadržaj' : 'Skip to content' }}</a>
    <div class="site-shell">
      <header class="site-header">
        <a class="brand" [routerLink]="href('home')" aria-label="Stickr">
          <img src="/brand/stickr.png" alt="" width="52" height="52" />
          <span>STICKR<small>BY NIGHTFALL STUDIO</small></span>
        </a>
        <nav class="top-nav" [attr.aria-label]="lang === 'bs' ? 'Glavna navigacija' : 'Main navigation'">
          <a [routerLink]="href('privacy')" [attr.aria-current]="page === 'privacy' ? 'page' : null">{{ t.privacy }}</a>
          <a [routerLink]="href('delete-account')" [attr.aria-current]="page === 'delete-account' ? 'page' : null">{{ t.deletion }}</a>
        </nav>
        <nav class="languages" aria-label="Language / Jezik">
          <a [routerLink]="href(page, 'en')" lang="en" aria-label="English" [attr.aria-current]="lang === 'en' ? 'true' : null">EN</a>
          <a [routerLink]="href(page, 'bs')" lang="bs" aria-label="Bosanski" [attr.aria-current]="lang === 'bs' ? 'true' : null">BS</a>
        </nav>
      </header>

      <main id="main" tabindex="-1">
        <section class="hero" [class.home-hero]="page === 'home'">
          <div class="hero-copy">
            <p class="eyebrow">{{ t.eyebrow }} <span aria-hidden="true">/</span> STICKR</p>
            <h1>{{ title }}</h1>
            <span class="brand-rule" aria-hidden="true"></span>
            <p class="lead">{{ intro }}</p>
            @if (page !== 'home') { <p class="updated">{{ t.updated }}</p> }
          </div>
          @if (page === 'home') {
            <div class="hero-art" aria-hidden="true"><div class="pack"><img src="/brand/stickr.png" alt="" width="260" height="260" /></div><span class="pack-note">THE COLLECTION IS YOURS.</span></div>
          }
        </section>

        @if (page === 'home') {
          <div class="feature-grid">
            <article class="feature privacy-feature">
              <span class="card-label">{{ t.privacy }}</span><h2>{{ t.privacyCard }}</h2><p>{{ t.privacyCardBody }}</p>
              <a class="button primary" [routerLink]="href('privacy')">{{ t.privacy }}</a>
            </article>
            <article class="feature deletion-feature">
              <span class="card-label">{{ t.deletion }}</span><h2>{{ t.deletionCard }}</h2><p>{{ t.deletionCardBody }}</p>
              <a class="button outline" [routerLink]="href('delete-account')">{{ t.deletion }}</a>
            </article>
          </div>
        } @else {
          <div class="document-layout">
            <aside class="contents"><h2>{{ t.contents }}</h2>
              <nav [attr.aria-label]="t.contents">@for (section of sections; track section.id) {
                <a [routerLink]="href(page)" [fragment]="section.id">{{ section.title }}</a>
              }</nav>
              <a class="contact-link" [href]="supportLink">{{ t.contact }}</a>
            </aside>
            <article class="document">
              @for (section of sections; track section.id) {
                <section [id]="section.id" class="document-section">
                  <h2>{{ section.title }}</h2>
                  @for (paragraph of section.paragraphs; track $index) { <p>{{ paragraph }}</p> }
                </section>
              }
              @if (page === 'delete-account') {
                <section class="request-panel" id="contact">
                  <span class="card-label">NIGHTFALL STUDIO</span><h2>{{ t.contactTitle }}</h2><p>{{ t.contactBody }}</p>
                  <a class="email-address" [href]="supportLink">{{ email }}</a>
                  <div class="request-actions"><a class="button primary" [href]="deletionLink">{{ t.draft }}</a>
                    <button type="button" class="button outline" (click)="copyEmail()">{{ t.copyEmail }}</button></div>
                  <p class="feedback" role="status">{{ feedback() }}</p>
                  <p class="notice">{{ t.allDevices }}</p>
                </section>
              } @else {
                <section class="provider-links"><h2>{{ lang === 'bs' ? 'Politike pružalaca usluga' : 'Provider privacy information' }}</h2>
                  <a href="https://firebase.google.com/support/privacy" rel="noopener noreferrer">Firebase</a>
                  <a href="https://policies.google.com/privacy" rel="noopener noreferrer">Google</a>
                  <a href="https://vercel.com/legal/privacy-policy" rel="noopener noreferrer">Vercel</a>
                  <a [routerLink]="href('delete-account')">{{ t.deletion }}</a>
                </section>
              }
            </article>
          </div>
        }
      </main>

      <footer class="site-footer">
        <div class="footer-brand"><span>{{ t.footer }}</span><img src="/brand/nightfall-wordmark.png" alt="Nightfall Studio" width="142" height="52" loading="lazy" /></div>
        <nav [attr.aria-label]="lang === 'bs' ? 'Pravne informacije' : 'Legal information'">
          <a [routerLink]="href('privacy')">{{ t.privacy }}</a><a [routerLink]="href('delete-account')">{{ t.deletion }}</a>
          <a [href]="supportLink">{{ t.contact }}</a>
        </nav>
        <a class="footer-email" [href]="supportLink">{{ email }}</a>
        <a class="to-top" [href]="href(page) + '#main'">{{ t.top }}</a>
      </footer>
    </div>
  `,
})
export class PublicPage {
  private readonly route = inject(ActivatedRoute);
  readonly lang: Language = this.route.snapshot.data['lang'];
  readonly page: Page = this.route.snapshot.data['page'];
  readonly t = copy[this.lang];
  readonly email = SUPPORT;
  readonly supportLink = 'mailto:' + SUPPORT;
  readonly deletionLink = this.supportLink + '?subject=' + encodeURIComponent(this.t.subject) + '&body=' + encodeURIComponent(this.t.emailBody);
  readonly sections = this.page === 'privacy' ? privacy[this.lang] : deletion[this.lang];
  readonly title = this.page === 'home' ? this.t.title : this.page === 'privacy' ? this.t.privacy : this.t.deletion;
  readonly intro = this.page === 'home' ? this.t.intro : this.page === 'privacy' ? this.t.privacyIntro : this.t.deletionIntro;
  readonly feedback = signal('');

  constructor() {
    inject(DOCUMENT).documentElement.lang = this.lang;
    inject(Title).setTitle(this.title + ' | Stickr — Nightfall Studio');
  }

  href(page: Page, lang: Language = this.lang) {
    return (lang === 'bs' ? '/bs' : '') + (page === 'home' ? '/' : '/' + page);
  }

  async copyEmail() {
    try { await navigator.clipboard.writeText(SUPPORT); this.feedback.set(this.t.copied); }
    catch { this.feedback.set(this.t.copyFailed); }
  }
}
