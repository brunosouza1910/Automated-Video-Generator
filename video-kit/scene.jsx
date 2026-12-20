import React from 'react';
import {registerRoot, Composition, AbsoluteFill, Audio, staticFile, useCurrentFrame} from 'remotion';
function Scene() {
  const f=useCurrentFrame();
  return <AbsoluteFill style={{background:'#071724',color:'white',fontFamily:'sans-serif',justifyContent:'center',padding:55}}>
    <Audio src={staticFile('test.wav')}/>
    <div style={{color:'#ffcc33',letterSpacing:5,fontSize:24}}>TESTE DE VÍDEO</div>
    <h1 style={{fontSize:68}}>Português<br/>do Brasil</h1>
    <div style={{height:10,width:(f+1)/1.2+'%',background:'#ffcc33'}}/>
  </AbsoluteFill>;
}
registerRoot(()=> <Composition id="Teste" component={Scene} width={720} height={1280} fps={24} durationInFrames={120}/>);
