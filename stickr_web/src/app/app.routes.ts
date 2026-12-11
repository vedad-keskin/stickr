import { Routes } from '@angular/router';
import { PublicPage } from './public-page';

export const routes: Routes = [
  {path: '', component: PublicPage, data: {lang: 'en', page: 'home'}},
  {path: 'privacy', component: PublicPage, data: {lang: 'en', page: 'privacy'}},
  {path: 'delete-account', component: PublicPage, data: {lang: 'en', page: 'delete-account'}},
  {path: 'bs', component: PublicPage, data: {lang: 'bs', page: 'home'}},
  {path: 'bs/privacy', component: PublicPage, data: {lang: 'bs', page: 'privacy'}},
  {path: 'bs/delete-account', component: PublicPage, data: {lang: 'bs', page: 'delete-account'}},
];
