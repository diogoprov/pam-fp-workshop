-- 🔗 Transforma código inline como `select_clips()` ou `crywolf::fp_occu()`
-- em link para a página de referência do pacote (sheepdog ou crywolf).
-- O mapa vem de filters/funcoes.json (gerado por tools/gerar_links_funcoes.py).
-- Só código inline que começa com nome(...) e cujo nome está no mapa vira link;
-- blocos de código não são tocados.

local mapa = nil

local function carregar()
  local caminho = quarto.utils.resolve_path("funcoes.json")
  local f = io.open(caminho, "r")
  if not f then
    quarto.log.warning("links-funcoes: não achei " .. caminho)
    return {}
  end
  local texto = f:read("a")
  f:close()
  return quarto.json.decode(texto)
end

function Code(el)
  if mapa == nil then mapa = carregar() end
  local pkg, nome = el.text:match("^([%w%.]+)::([%w_%.]+)%(")
  if not nome then nome = el.text:match("^([%w_%.]+)%(") end
  if not nome then return nil end
  local alvo = mapa[nome]
  if not alvo then return nil end
  if pkg and pkg ~= alvo.pkg then return nil end
  return pandoc.Link(el, alvo.url, alvo.pkg .. "::" .. nome)
end

-- Percurso padrão (de baixo para cima): o Code vira Link primeiro. Se ele já
-- estava dentro de um link escrito à mão, o Link de fora desfaz o nosso, para
-- não haver link dentro de link.
local function desaninhar(el)
  el.content = el.content:walk({ Link = function(l) return l.content end })
  return el
end

return {
  { Code = Code, Link = desaninhar }
}
