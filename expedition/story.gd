class_name FlightStory
extends RefCounted

const TITLES := ["O Sonho","Além da Atmosfera","O Primeiro Passo","O Planeta Vermelho","Fronteiras do Sistema Solar","O Salto Interestelar","Ecos do Desconhecido","O Grande Silêncio","Além das Estrelas","O Legado"]
const RANKS := ["Candidato","Astronauta em treinamento","Astronauta júnior","Astronauta","Especialista de missão","Astronauta veterano","Comandante de missão","Comandante de expedição","Explorador interestelar","Diretor de exploração","Pioneiro galáctico"]
# capítulo, local, interação, objetivo, transmissão, respostas opcionais
const TASKS := [
	[0,"earth","lia","Apresente-se a Lia na recepção","Lia • Quando minha mãe levava o rádio para o quintal, dizia que o chiado era o mar da Lua. O que trouxe você até aqui?","Quero entender os sinais.","Quero chegar onde ninguém foi."],
	[0,"earth","med","Faça o exame na enfermaria","Ivo • Pulso regular. Guarde este remendo no bolso da luva. Se a pressão cair, olhar a mochila já é tarde."],
	[0,"earth","sim","Treine no simulador","Lia • A antena saiu do eixo e o rádio ficou mudo. Antes de gastar energia, procure a estrela fixa e alinhe a mira."],
	[0,"earth","scope","Calibre o telescópio","Mara • A cada onze pulsos vem um intervalo. Deixei o gravador ligado três noites. A pausa continua no mesmo lugar."],
	[0,"earth","gate","Embarque no módulo Aurora","Lia • A vaga era de um operador de rádio. Agora a cadeira é sua. Leve a gravação."],
	[1,"ship","engine","Ative a energia de bordo","Ivo • Corrente estável. Aqui em órbita um empurrão continua até você frear. Use impulsos curtos."],
	[1,"ship","scope","Ajuste o receptor orbital","Mara • A pausa sumiu atrás da Terra e voltou no outro lado. A origem está lá fora."],
	[1,"ship","lab","Compare os dois registros","Mara • Encontrei um eco no solo lunar. Se enviarmos os dados agora, outras equipes podem ouvir junto.","Abrir o arquivo à rede.","Manter o canal reservado."],
	[2,"ship","travel","Ponte • Trace uma rota para a Lua","Lia • A luz no chão é o reflexo da Terra. Desça pela escotilha e procure o basalto escuro."],
	[2,"surface","rock","Lua • Recolha uma amostra","Ivo • O vidro na rocha registra impactos. Vamos comparar a vibração do solo com a do receptor."],
	[2,"surface","sensor","Lua • Instale o sensor sísmico","Mara • O tremor é nosso. O intervalo vem de Marte. Volte pela escotilha, a ponte já tem as coordenadas."],
	[3,"ship","travel","Ponte • Viaje até Marte","Lia • Perdemos contato com a estação do vale. O vento está carregando poeira fina, fique de olho na energia."],
	[3,"surface","base","Marte • Monte um abrigo","Ivo • O abrigo já tem ar. Encontrei um repetidor sob o painel. Está enviando a última mensagem da equipe."],
	[3,"surface","relay","Marte • Repare o repetidor","Voz gravada • Seguimos o pulso até Ceres. Se estiverem ouvindo, nosso mapa ainda está no repetidor. Há carga para um envio.","Enviar a posição da equipe.","Recuperar o mapa científico."],
	[4,"ship","crew","Reúna sua equipe no convés","Lia • Ivo conhece o casco. Mara reconhece até um sussurro no meio da estática. Quem assume a vigília?","Ivo assume a manutenção.","Mara acompanha o sinal."],
	[4,"ship","travel","Ponte • Alcance Ceres","Mara • O gravador da equipe está numa fratura perto do polo. Entre pela caverna."],
	[4,"cave","archive","Ceres • Recupere o gravador na caverna","Gravador • Passamos a noite desenhando curvas de luz na parede. Onze pontos e um vazio. Europa é a última marca."],
	[4,"ship","travel","Ponte • Viaje para Europa","Ivo • A radiação aqui é forte. Use a sonda do observatório para medir o gelo sem sair da nave."],
	[4,"ship","scope","Lance uma sonda sobre Europa","Mara • As fraturas formam um mapa de atrasos de rádio. A escala só fecha se incluirmos outra estrela."],
	[5,"ship","engine","Prepare o motor experimental","Ivo • As bobinas estão frias. A primeira passagem dobra o trajeto no nosso modelo experimental. Vamos testar a menor distância."],
	[5,"ship","travel","Ponte • Faça o primeiro salto indicado","Lia • Confirmei a posição pelo desvio das estrelas. Estamos mesmo do outro lado."],
	[6,"surface","sensor","Instale um receptor no novo mundo","Mara • A pausa dura exatamente o tempo que o nosso rádio leva para responder. Desligue a transmissão e procure o eco na caverna."],
	[6,"cave","archive","Investigue as inscrições subterrâneas","Mara • São marcas de erosão em volta de uma cavidade regular. Pode ser natural. Se tocarmos nela, perderemos o primeiro registro intacto.","Observar à distância.","Medir por contato."],
	[7,"ship","lab","Analise o padrão de silêncio","Lia • Sobrepus as datas. Cada intervalo coincide com um transmissor que se calou. O último é o nosso."],
	[7,"ship","crew","Escolha o protocolo de resposta","Mara • E se o intervalo fosse a única parte da mensagem que conseguimos ouvir? Temos uma órbita para decidir.","Manter silêncio e observar.","Responder com onze pulsos."],
	[8,"ship","travel","Ponte • Comande a segunda travessia","Lia • A rede nos entregou o comando. Precisamos de um ponto de escuta que sobreviva à nossa partida."],
	[8,"surface","base","Instale a segunda estação de escuta","Ivo • A primeira lâmpada da estação acendeu. Quem ficar ali vai ver nosso Sol como um ponto entre milhares."],
	[8,"surface","sensor","Ligue as duas estações","Mara • Agora ouvimos os dois lados do intervalo. É uma janela de comunicação. Alguém precisa decidir quem recebe a chave."],
	[9,"ship","scope","Registre a última transmissão","Lia • O rádio da minha mãe fazia o mesmo som. Gostaria que ela pudesse ouvir o que veio depois."],
	[9,"ship","bridge","Determine o destino da rede","Conselho • A rede pode virar um observatório aberto ou orientar novas expedições. A decisão é sua.","Abrir o observatório.","Fundar uma rota de exploração."]
]

static func ending(d: Dictionary) -> String:
	return ("A rede agora " + ("publica suas medições para todos." if d.choices.get(29,0)==0 else "guia as primeiras frotas civis.") +
		(" A equipe de Marte voltou para casa." if d.choices.get(13,0)==0 else " O mapa de Marte preservou novas rotas, mas a equipe continua desaparecida.") +
		(" Uma pausa permanece no rádio." if d.choices.get(24,0)==0 else " A estação recebeu onze pulsos de volta. A origem continua incerta.") + " A exploração continua.")
