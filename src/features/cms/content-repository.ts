import 'server-only';

import { z } from 'zod';

import { isSupabaseConfigured } from '@/config/env';
import type { FaqCategory } from '@/content/faq';
import { faq as staticFaq } from '@/content/faq';
import type { NewsItem } from '@/content/news';
import { news as staticNews } from '@/content/news';
import type { Locale } from '@/i18n/config';
import { createSupabaseServerClient } from '@/lib/supabase/server';

/**
 * 公開コンテンツの取得（標準 §30）。
 * - 正本（Single Source of Truth）は DB の `published_content` ビュー（承認・公開済み・公開時刻到来のもののみ）
 * - Supabase 未接続の環境では、リポジトリ内の初期コンテンツ（src/content）を表示する
 * - 本文は構造化データとして検証し、HTML として解釈しない（XSS 対策）
 */
const newsBody = z.object({ date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/), paragraphs: z.array(z.string().max(5000)).max(50) });
const faqBody = z.object({ category: z.string().max(100), answer: z.string().max(5000) });

type Row = { slug: string; title: string; body: unknown; sort_order: number; publish_at: string };

async function fetchPublished(type: 'NEWS' | 'FAQ', locale: Locale): Promise<Row[] | null> {
  if (!isSupabaseConfigured()) return null;
  try {
    const supabase = await createSupabaseServerClient();
    const { data, error } = await supabase
      .from('published_content')
      .select('slug, title, body, sort_order, publish_at')
      .eq('type', type)
      .eq('locale', locale)
      .order('sort_order')
      .order('publish_at', { ascending: false })
      .limit(200);
    if (error) {
      console.error('[cms] failed to load content', error.code);
      return null;
    }
    return data as Row[];
  } catch (e) {
    console.error('[cms] unexpected error', e instanceof Error ? e.name : 'unknown');
    return null;
  }
}

export async function getNews(locale: Locale): Promise<{ items: NewsItem[]; source: 'cms' | 'static' }> {
  const rows = await fetchPublished('NEWS', locale);
  if (!rows) return { items: staticNews[locale], source: 'static' };
  const items = rows.flatMap((r) => {
    const b = newsBody.safeParse(r.body);
    return b.success ? [{ date: b.data.date, title: r.title, body: b.data.paragraphs.join('\n') }] : [];
  });
  return { items: items.sort((a, b) => b.date.localeCompare(a.date)), source: 'cms' };
}

export async function getFaq(locale: Locale): Promise<{ categories: FaqCategory[]; source: 'cms' | 'static' }> {
  const rows = await fetchPublished('FAQ', locale);
  if (!rows) return { categories: staticFaq[locale], source: 'static' };
  const map = new Map<string, FaqCategory>();
  for (const r of rows) {
    const b = faqBody.safeParse(r.body);
    if (!b.success) continue;
    const cat = map.get(b.data.category) ?? { title: b.data.category, items: [] };
    cat.items.push({ q: r.title, a: b.data.answer });
    map.set(b.data.category, cat);
  }
  return { categories: [...map.values()], source: 'cms' };
}
