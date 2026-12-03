"""Rerun the language-server declarations and proof goals without touching neighboring checkouts."""
from pathlib import Path
import os,sys,json,asyncio
from mcp import ClientSession,StdioServerParameters
from mcp.client.stdio import stdio_client
r=Path(__file__).resolve().parent;src=r.parents[2]
async def main():
  files=['LeanWebP/Decoder/Lookup8.lean','LeanWebP/Decoder/Fast/FusedBuilder.lean','LeanWebP/Decoder/Fast/StreamBuckets.lean','LeanWebP/Decoder/Fast/StreamedDescriptors.lean','LeanWebP/Decoder/Fast/LengthReservoir.lean','LeanWebP/Decoder/Fast/CodeLengths.lean','LeanWebP/Decoder/Decode.lean']
  results={'diagnostics':[],'proofs':[]}
  srv=StdioServerParameters(command='lean-lsp-mcp',cwd=str(src),env={**os.environ,'LEAN_PROJECT_PATH':str(src)})
  async with stdio_client(srv) as (rd,wr),ClientSession(rd,wr) as ls:
    await ls.initialize()
    async def call(key,**args):
      a=await ls.call_tool(key,args);assert not a.is_error
      return json.loads(a.content[0].text)
    for f in files:
      d=await call('lean_diagnostic_messages',file_path=str(src/f));assert d['success'] and not d['items'] and not d.get('partial')
      results['diagnostics'].append([f,{'result':d}])
    for j,line in [(0,482),(3,209),(6,14)]:
      f=files[j];d=await call('lean_goal',file_path=str(src/f),line=line);results['proofs'].append([f,line,d])
  (r/'evidence/lsp.json').write_text(json.dumps(results,indent=2)+'\n')
asyncio.run(main())
