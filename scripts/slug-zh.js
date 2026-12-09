/**
 * 中文文件名 → 拼音 URL
 *
 * 背景：Hexo 的文章 slug 取自「文件名」，permalink 里的 :title 就是 slug。
 * 所以在图形化工具（HexoHub 等）里用中文标题新建文章时，URL 会变成
 * /posts/%E4%BD%BF%E7%94%A8-hexohub-.../ 这种一大串百分号编码。
 *
 * 做法：Hexo 计算 post.path 时会依次执行 post_permalink 过滤器链，
 * 默认规则先算出 "posts/<slug>/"，本过滤器接在后面，把其中含中文的
 * 路径段替换成拼音。只改 URL，front-matter 里的 title 仍是中文。
 *
 *   使用 HexoHub 搭建博客  →  posts/shi-yong-hexohub-da-jian-bo-ke/
 *
 * 纯英文/数字的路径不受影响，老文章的链接永远稳定。
 */

const { pinyin } = require('pinyin-pro');

const ASCII_ONLY = /^[\x00-\x7F]+$/;

function toPinyinSlug(raw) {
  return pinyin(raw, { toneType: 'none', type: 'array', nonZh: 'consecutive' })
    .join('-')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

hexo.extend.filter.register('post_permalink', function (pathOrPost) {
  // 默认过滤器已把 doc 换成路径字符串；若拿到的是 doc，交给下游处理
  if (typeof pathOrPost !== 'string') return pathOrPost;
  if (ASCII_ONLY.test(pathOrPost)) return pathOrPost;

  const rewritten = pathOrPost
    .split('/')
    .map((segment) => {
      if (!segment || ASCII_ONLY.test(segment)) return segment;
      // 保留扩展名（.html 之类）
      const dot = segment.lastIndexOf('.');
      const head = dot > 0 ? segment.slice(0, dot) : segment;
      const tail = dot > 0 ? segment.slice(dot) : '';
      const slug = toPinyinSlug(head);
      if (!slug) return segment;
      hexo.log.debug(`slug-zh: ${head} → ${slug}`);
      return slug + tail;
    })
    .join('/');

  return rewritten;
});
