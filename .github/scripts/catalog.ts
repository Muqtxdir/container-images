// Writes the catalog: every image folder with a README.md, and its builds in the registry.
import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';

const { REGISTRY, FOLDERS, ASSETS, OUTPUT } = process.env;
const [host, ...repository] = REGISTRY!.split('/');
const namespace = repository.join('/');

async function getToken(image: string) {
  const res = await fetch(`https://${host}/token?scope=repository:${namespace}/${image}:pull`);
  return (await res.json()).token;
}

async function get(image: string, path: string, token: string) {
  const res = await fetch(`https://${host}/v2/${namespace}/${image}/${path}`, {
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json',
    },
  });
  if (!res.ok) throw new Error(`${image}/${path}: ${res.status}`);
  return res;
}

// `latest` first, then names, then versions.
function rank(tag: string) {
  return tag === 'latest' ? 0 : /^\d/.test(tag) ? 2 : 1;
}

function compareTags(a: string, b: string) {
  return rank(a) - rank(b) || a.localeCompare(b);
}

function readReadme(folder: string) {
  const lines = readFileSync(`${folder}/README.md`, 'utf8').split('\n').map((line) => line.trim());
  const title = lines.find((line) => line.startsWith('# '))?.slice(2) ?? '';
  const summary = lines.find((line) => line && !line.startsWith('#')) ?? '';
  return { title, summary };
}

async function readPlatform(image: string, token: string, { digest, platform }) {
  const manifest = await (await get(image, `manifests/${digest}`, token)).json();
  const config = await (await get(image, `blobs/${manifest.config.digest}`, token)).json();
  return {
    name: `${platform.os}/${platform.architecture}`,
    size: manifest.layers.reduce((sum, layer) => sum + layer.size, 0),
    created: config.created.replace(/\.\d+/, ''),
  };
}

async function readBuild(image: string, token: string, { tags, digest, index }) {
  // Attestations are listed as platform unknown/unknown.
  const entries = index.manifests.filter(({ platform }) => platform.os !== 'unknown');
  const platforms = await Promise.all(entries.map((entry) => readPlatform(image, token, entry)));
  return {
    tags: tags.sort(compareTags),
    description: index.annotations?.['org.opencontainers.image.description'] ?? '',
    digest,
    updated: platforms.map((platform) => platform.created).sort().at(-1),
    platforms: Object.fromEntries(platforms.map(({ name, size }) => [name, size])),
  };
}

async function readBuilds(image: string) {
  const token = await getToken(image);
  const { tags } = await (await get(image, 'tags/list', token)).json();

  // Each tag's index, and its digest: tags sharing a digest are one build.
  const tagged = await Promise.all(
    tags.map(async (tag: string) => {
      const res = await get(image, `manifests/${tag}`, token);
      return { tag, digest: res.headers.get('docker-content-digest'), index: await res.json() };
    }),
  );
  const builds = new Map();
  for (const { tag, digest, index } of tagged) {
    if (!builds.has(digest)) builds.set(digest, { tags: [], digest, index });
    builds.get(digest).tags.push(tag);
  }

  const read = await Promise.all([...builds.values()].map((build) => readBuild(image, token, build)));
  return read.sort((a, b) => compareTags(a.tags[0], b.tags[0]));
}

async function readImage(name: string, folder: string) {
  try {
    const builds = await readBuilds(name);
    return [name, { ...readReadme(folder), logo: `${folder}/logo.svg`, readme: `${folder}/README.md`, builds }];
  } catch (error) {
    console.warn(`Skipping ${name}: ${error.message}`);
    return null;
  }
}

const folders = FOLDERS!.split(' ').flatMap((parent) =>
  readdirSync(parent)
    .sort()
    .map((name) => ({ name, folder: `${parent}/${name}` }))
    .filter(({ folder }) => existsSync(`${folder}/README.md`)),
);
const images = await Promise.all(folders.map(({ name, folder }) => readImage(name, folder)));

const catalog = {
  version: 1,
  generated: new Date().toISOString(),
  registry: REGISTRY,
  assets: ASSETS,
  images: Object.fromEntries(images.filter((image) => image !== null)),
};
writeFileSync(OUTPUT!, JSON.stringify(catalog));
console.log(`${OUTPUT}: ${Object.keys(catalog.images).length} images`);
