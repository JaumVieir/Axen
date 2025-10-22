/*
  # Sistema de Processos Judiciais

  ## Tabelas Criadas
  
  ### 1. `judicial_processes` - Processos Judiciais
    - `id` (uuid, primary key) - Identificador único
    - `process_number` (text, unique, not null) - Número do processo
    - `title` (text, not null) - Título/descrição do processo
    - `court` (text) - Tribunal/vara
    - `status` (text) - Status do processo (ativo, arquivado, etc)
    - `last_movement_date` (timestamptz) - Data da última movimentação
    - `created_at` (timestamptz) - Data de criação
    - `updated_at` (timestamptz) - Data de atualização
  
  ### 2. `process_movements` - Movimentações dos Processos
    - `id` (uuid, primary key) - Identificador único
    - `process_id` (uuid, foreign key) - Referência ao processo
    - `type` (text, not null) - Tipo (administrativa ou judicial)
    - `description` (text, not null) - Descrição da movimentação
    - `movement_date` (timestamptz, not null) - Data da movimentação
    - `created_at` (timestamptz) - Data de criação
    - `updated_at` (timestamptz) - Data de atualização
  
  ## Segurança
    - RLS habilitado em todas as tabelas
    - Políticas para SELECT, INSERT, UPDATE e DELETE
    - Acesso público para demonstração (pode ser ajustado posteriormente)
*/

-- Criar tabela de processos judiciais
CREATE TABLE IF NOT EXISTS judicial_processes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  process_number text UNIQUE NOT NULL,
  title text NOT NULL,
  court text DEFAULT '',
  status text DEFAULT 'ativo',
  last_movement_date timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Criar tabela de movimentações
CREATE TABLE IF NOT EXISTS process_movements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  process_id uuid NOT NULL REFERENCES judicial_processes(id) ON DELETE CASCADE,
  type text NOT NULL CHECK (type IN ('administrativa', 'judicial')),
  description text NOT NULL,
  movement_date timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Criar índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_process_movements_process_id ON process_movements(process_id);
CREATE INDEX IF NOT EXISTS idx_process_movements_date ON process_movements(movement_date DESC);

-- Habilitar RLS
ALTER TABLE judicial_processes ENABLE ROW LEVEL SECURITY;
ALTER TABLE process_movements ENABLE ROW LEVEL SECURITY;

-- Políticas para judicial_processes (acesso público para demo)
CREATE POLICY "Anyone can view processes"
  ON judicial_processes FOR SELECT
  USING (true);

CREATE POLICY "Anyone can insert processes"
  ON judicial_processes FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can update processes"
  ON judicial_processes FOR UPDATE
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete processes"
  ON judicial_processes FOR DELETE
  USING (true);

-- Políticas para process_movements (acesso público para demo)
CREATE POLICY "Anyone can view movements"
  ON process_movements FOR SELECT
  USING (true);

CREATE POLICY "Anyone can insert movements"
  ON process_movements FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can update movements"
  ON process_movements FOR UPDATE
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete movements"
  ON process_movements FOR DELETE
  USING (true);

-- Trigger para atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_judicial_processes_updated_at
  BEFORE UPDATE ON judicial_processes
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_process_movements_updated_at
  BEFORE UPDATE ON process_movements
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();