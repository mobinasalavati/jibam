import sys, re
p = sys.argv[1]
s = open(p, encoding='utf-8', newline='').read()
def sub(a, b, text):
    assert text.count(a) == 1, (text.count(a), a)
    return text.replace(a, b)
s = sub('bucket.remainingSize >= file.sizeInBytes && bucket.files.length < MAX_BUCKET_FILE_COUNT',
        'bucket.remainingSize >= file.sizeInBytes && bucket.files.length < 1', s)
s, n = re.subn(r'\.sort\(\(a, b\) => b\.sizeInBytes - a\.sizeInBytes\);(\r?\n\t\tconst buckets)',
               r'.sort((a, b) => a.sizeInBytes - b.sizeInBytes);\1', s)
assert n == 1, n
k = s.index('const { update, stop } = renderProgress(counter, args.fileMap.size);')
a = 'const queue = new PQueue({ concurrency: 3 });'
k = s.index(a, k)
s = s[:k] + 'const queue = new PQueue({ concurrency: 1 });' + s[k+len(a):]
m = re.findall(r'if \(proxy\) \{\r?\n\t\t\(0, undici\.setGlobalDispatcher\)', s) if s.count('if (proxy) {') != 1 else ['if (proxy) {']
assert len(m) == 1, m
s = sub(m[0], 'if (!proxy) (0, undici.setGlobalDispatcher)(new undici.Agent({ headersTimeout: 0, bodyTimeout: 0, connectTimeout: 6e4 }));\n\t' + m[0], s)
open(p, 'w', encoding='utf-8', newline='').write(s)
