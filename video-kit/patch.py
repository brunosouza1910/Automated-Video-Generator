"""Ajustes locais para o fork arquivado do Short Video Maker."""
from pathlib import Path
def change(file,old,new):
    p=Path('src')/file
    src=p.read_text()
    if new in src: return
    if src.count(old)!=1: raise ValueError(f'Fonte inesperada em {p}: {old}')
    p.write_text(src.replace(old,new))
lib='short-creator/libraries/'
change('server/routers/mcp.ts','      capabilities: {','    }, { capabilities: {')
change(lib+'FFmpeg.ts','logger.info("FFmpeg path set to:", ffmpegInstaller.path);','logger.info({path: ffmpegInstaller.path}, "FFmpeg path set");')
change(lib+'Kokoro.ts','return Buffer.concat([header, ...dataParts]);','return Uint8Array.from(Buffer.concat([header, ...dataParts])).buffer;')
f=lib+'Pexels.test.ts'
change(f,'import { test,','import { afterEach, test,')
change(f,'test("test pexels"', 'afterEach(() => { nock.cleanAll(); });\n\ntest("test pexels"')
change(f,'  expect(async () =>','  await expect(async () =>')
change(f,'.times(2)', '.times(3)')
p=Path('src')/f
a,b=p.read_text().split('test("should retry 3 times"')
b=b.replace('findVideo(["dog"], 2.4, [])','findVideo(["dog"], 2.4, [], OrientationEnum.portrait, 150)').replace('console.log(video);','expect(nock.isDone()).toBe(true);')
p.write_text(a+'test("should retry 3 times"'+b)
