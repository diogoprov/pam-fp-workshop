/**
 * Formulário de inscrição da versão remota (sheepdog + crywolf)
 *
 * Cria um Google Forms na conta de quem roda, com uma planilha de respostas.
 * Como usar:
 *   1. Abra https://script.google.com e crie um projeto novo.
 *   2. Cole este arquivo, confira os ⚙️ Settings e salve.
 *   3. Rode criarFormulario() e autorize o acesso.
 *   4. Os links aparecem no registro de execução.
 *   5. Revise o formulário, publique-o e responda uma vez, como teste.
 * Cada execução cria um formulário NOVO; apague os que sobrarem.
 */

// ⚙️ Settings
const TITULO = 'Inscrição: falsos positivos em monitoramento acústico (sheepdog + crywolf)';
const SITE = 'https://provetelab.org/pam-fp-workshop/cronograma-remoto.html';
const CONTATO = '';  // e-mail da equipe, mostrado no formulário (obrigatório)
const DATAS = 'As datas serão definidas a partir das respostas.'; // troque quando houver datas

function criarFormulario() {
  if (!CONTATO) throw new Error('Preencha CONTATO nos Settings.');
  const f = FormApp.create(TITULO);
  f.setDescription(
      'Treinamento remoto nos pacotes de R sheepdog e crywolf: da saída do BirdNET ao ' +
      'modelo de ocupação com falsos positivos. Com Diogo B. Provete e Liliana Piatti.\n\n' +
      'Formatos e programa: ' + SITE + '\n' + DATAS + '\n\n' +
      'Leva cerca de 5 minutos. As respostas servem para selecionar e organizar as ' +
      'turmas, são vistas só pela equipe e não serão repassadas. Para apagar as suas, ' +
      'escreva para ' + CONTATO + '.')
    .setCollectEmail(true)
    .setProgressBar(true)
    .setConfirmationMessage('Recebemos a sua inscrição. Avisaremos por e-mail quando as datas saírem.');

  // auxiliares
  const texto = (t, ajuda, obrig) =>
    f.addTextItem().setTitle(t).setHelpText(ajuda || '').setRequired(!!obrig);
  const uma = (t, op, ajuda, outro) =>
    f.addMultipleChoiceItem().setTitle(t).setChoiceValues(op).setHelpText(ajuda || '')
      .showOtherOption(!!outro).setRequired(true);
  const varias = (t, op, ajuda, outro, obrig) =>
    f.addCheckboxItem().setTitle(t).setChoiceValues(op).setHelpText(ajuda || '')
      .showOtherOption(!!outro).setRequired(!!obrig);

  // 1. Você
  texto('Nome', '', true);
  texto('Instituição ou empresa', '', true);
  texto('Cidade, estado e país', 'Para acertar o fuso.', true);
  uma('Situação atual', ['Graduação', 'Mestrado', 'Doutorado', 'Pós-doutorado',
    'Docente ou pesquisador(a)', 'Órgão ambiental ou unidade de conservação',
    'Consultoria', 'ONG'], '', true);

  // 2. Formato
  f.addPageBreakItem().setTitle('O que você procura');
  varias('De que formatos quer participar?', [
    'Webinar (1h15, aberto)',
    'Oficina (3h30)',
    'Curso completo (5 sessões de 3h, com tarefas)',
    'Módulo 0: organizar dados, anotar e treinar um classificador (2 sessões de 3h)'
  ], '', false, true);
  varias('Em que horários poderia participar?', ['Manhã', 'Tarde', 'Noite'],
    'Horário de Brasília, de segunda a sexta.', false, true);
  uma('Se for selecionado(a) para o curso completo, consegue reservar de 1 a 2 horas para a tarefa entre as sessões?',
    ['Sim', 'Talvez', 'Não', 'Não quero fazer o curso completo']);
  uma('Prefere a turma em que idioma?', ['Português', 'Inglês', 'Tanto faz']);

  // 3. Dados
  f.addPageBreakItem().setTitle('Os seus dados')
    .setHelpText('Não é preciso ter dados próprios: há um conjunto público para as práticas.');
  uma('Em que etapa você está?', [
    'Ainda não tenho gravações',
    'Tenho gravações, mas não rodei nenhum classificador',
    'Já rodei o BirdNET ou outro classificador',
    'Já validei detecções',
    'Já ajustei modelos de ocupação com dados acústicos'
  ], 'Marque a mais avançada.');
  varias('Que grupos você estuda?', ['Aves', 'Anuros', 'Morcegos', 'Outros mamíferos', 'Insetos'],
    '', true, true);
  uma('Quantos sítios de gravação?', ['Nenhum ainda', '1 a 9', '10 a 29', '30 a 99', '100 ou mais']);
  uma('Que classificador usa?', ['Nenhum', 'BirdNET, modelo padrão', 'BirdNET, classificador próprio',
    'Perch', 'Arbimon'], '', true);
  texto('Que versão do BirdNET?', 'Se usar; por exemplo, 2.4 ou 3.0.');
  uma('Tem covariáveis dos sítios (hábitat, clima etc.)?', ['Sim', 'Em parte', 'Não', 'Ainda não tenho sítios']);
  f.addParagraphTextItem().setTitle('Que pergunta quer responder com os seus dados?')
    .setHelpText('Duas ou três frases. Ajuda a formar as duplas e a clínica. ' +
      'Não informe coordenadas nem localidades de espécies ameaçadas.');

  // 4. Experiência e computador
  f.addPageBreakItem().setTitle('Experiência e computador');
  f.addGridItem().setTitle('Quanta experiência você tem com...')
    .setRows(['R', 'Modelos lineares generalizados', 'Modelos de ocupação', 'Estatística bayesiana'])
    .setColumns(['Nenhuma', 'Pouca', 'Uso às vezes', 'Uso sempre']).setRequired(true);
  uma('Sistema operacional', ['Windows', 'macOS', 'Linux']);
  uma('Pode instalar programas nesse computador?', ['Sim', 'Só com autorização', 'Não'],
    'O curso completo exige um compilador e o CmdStan.');
  uma('Memória RAM', ['Menos de 8 GB', '8 GB', '16 GB ou mais', 'Não sei']);
  f.addParagraphTextItem().setTitle('Precisa de algum recurso de acessibilidade?')
    .setHelpText('Por exemplo, legendas. As práticas de escuta usam áudio e espectrograma.');

  // 5. Final
  f.addPageBreakItem().setTitle('Para terminar');
  uma('Você já conhecia o sheepdog ou o crywolf?',
    ['Não', 'Já tinha ouvido falar', 'Já usei o sheepdog', 'Já usei o crywolf', 'Já usei os dois']);
  uma('Como soube deste treinamento?', ['Colega ou orientador(a)', 'Redes sociais',
    'Lista de e-mails', 'Congresso', 'Site dos pacotes'], '', true);
  varias('Contato depois do treinamento (opcional)', [
    'Quero receber notícias do sheepdog e do crywolf por e-mail',
    'Aceito responder uma pesquisa curta três meses depois'
  ], 'Não influencia a seleção.');

  // Planilha de respostas
  const planilha = SpreadsheetApp.create('Respostas: ' + TITULO);
  f.setDestination(FormApp.DestinationType.SPREADSHEET, planilha.getId());

  Logger.log('Editar:    ' + f.getEditUrl());
  Logger.log('Responder: ' + f.getPublishedUrl());
  Logger.log('Respostas: ' + planilha.getUrl());
}
