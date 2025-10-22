<template>
  <div id="app">
    <div class="container">
      <header class="app-header">
        <div class="header-content">
          <div class="header-left">
            <div class="logo-icon">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M13 2L3 14h8l-1 8 10-12h-8l1-8z" fill="white" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </div>
            <div>
              <h1>Processos Judiciais</h1>
              <p class="header-subtitle">{{ processes.length }} processo{{ processes.length !== 1 ? 's' : '' }} cadastrado{{ processes.length !== 1 ? 's' : '' }}</p>
            </div>
          </div>
          <button @click="showNewProcessModal = true" class="btn-primary">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M12 5v14M5 12h14" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            </svg>
            Novo Processo
          </button>
        </div>
      </header>

      <div class="content">
        <div class="processes-list">
          <div class="search-box">
            <svg class="search-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <circle cx="11" cy="11" r="8" stroke="#6b7280" stroke-width="2"/>
              <path d="M21 21l-4.35-4.35" stroke="#6b7280" stroke-width="2" stroke-linecap="round"/>
            </svg>
            <input
              type="text"
              v-model="searchQuery"
              placeholder="Buscar processo..."
              class="search-input"
            />
          </div>

          <div class="processes-items">
            <div
              v-for="process in filteredProcesses"
              :key="process.id"
              @click="selectProcess(process)"
              :class="['process-item', { active: selectedProcess?.id === process.id }]"
            >
              <div class="process-avatar">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  <path d="M14 2v6h6M16 13H8M16 17H8M10 9H8" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
              </div>
              <div class="process-info">
                <div class="process-item-header">
                  <span class="process-number">{{ process.process_number }}</span>
                  <span class="process-date">{{ formatDate(process.last_movement_date || process.created_at) }}</span>
                </div>
                <div class="process-title">{{ process.title }}</div>
                <div class="process-footer">
                  <span class="process-court">{{ process.court || 'Sem tribunal' }}</span>
                  <span class="process-status" :class="process.status">{{ process.status }}</span>
                </div>
              </div>
            </div>

            <div v-if="filteredProcesses.length === 0" class="empty-state">
              <p>Nenhum processo encontrado</p>
            </div>
          </div>
        </div>

        <div class="process-details" v-if="selectedProcess">
          <div class="details-header">
            <div class="details-header-content">
              <div class="details-icon">
                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  <path d="M14 2v6h6M16 13H8M16 17H8M10 9H8" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
              </div>
              <div>
                <div class="details-meta">
                  <span class="process-status-badge" :class="selectedProcess.status">{{ selectedProcess.status }}</span>
                  <span class="details-number">{{ selectedProcess.process_number }}</span>
                </div>
                <h2>{{ selectedProcess.title }}</h2>
                <p class="details-court">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" stroke="currentColor" stroke-width="2"/>
                    <circle cx="12" cy="10" r="3" stroke="currentColor" stroke-width="2"/>
                  </svg>
                  {{ selectedProcess.court }}
                </p>
              </div>
            </div>
            <div class="details-actions">
              <button @click="openEditProcessModal" class="btn-secondary">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
                Editar
              </button>
              <button @click="confirmDeleteProcess" class="btn-danger">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
                Excluir
              </button>
            </div>
          </div>

          <div class="movements-section">
            <div class="movements-header">
              <div>
                <h3>Movimentações</h3>
                <p class="movements-count">{{ movements.length }} movimentação{{ movements.length !== 1 ? 'ões' : '' }}</p>
              </div>
              <button @click="showNewMovementModal = true" class="btn-primary btn-sm">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                  <path d="M12 5v14M5 12h14" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                </svg>
                Nova Movimentação
              </button>
            </div>

            <div class="movements-list">
              <div
                v-for="movement in movements"
                :key="movement.id"
                class="movement-item"
              >
                <div class="movement-icon" :class="movement.type">
                  <svg v-if="movement.type === 'judicial'" width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M3 21h18M6 18h12M4 3h16l-8 12-8-12z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                  <svg v-else width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M4 4h16v16H4z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                    <path d="M9 9h6M9 15h6" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                  </svg>
                </div>
                <div class="movement-type-badge" :class="movement.type">
                  {{ movement.type === 'judicial' ? 'Judicial' : 'Administrativa' }}
                </div>
                <div class="movement-content">
                  <div class="movement-date">{{ formatDateTime(movement.movement_date) }}</div>
                  <div class="movement-description">{{ movement.description }}</div>
                </div>
                <div class="movement-actions">
                  <button @click="editMovement(movement)" class="btn-icon">✏️</button>
                  <button @click="confirmDeleteMovement(movement)" class="btn-icon">🗑️</button>
                </div>
              </div>

              <div v-if="movements.length === 0" class="empty-state">
                <p>Nenhuma movimentação cadastrada</p>
              </div>
            </div>
          </div>
        </div>

        <div v-else class="empty-details">
          <svg width="120" height="120" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" stroke="#e5e7eb" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
            <path d="M14 2v6h6M16 13H8M16 17H8M10 9H8" stroke="#e5e7eb" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
          </svg>
          <h3>Selecione um processo</h3>
          <p>Escolha um processo da lista para ver os detalhes e movimentações</p>
        </div>
      </div>
    </div>

    <div v-if="showNewProcessModal" class="modal" @click.self="showNewProcessModal = false">
      <div class="modal-content">
        <h2>Novo Processo</h2>
        <form @submit.prevent="createProcess">
          <div class="form-group">
            <label>Número do Processo*</label>
            <input type="text" v-model="newProcess.process_number" required />
          </div>
          <div class="form-group">
            <label>Título*</label>
            <input type="text" v-model="newProcess.title" required />
          </div>
          <div class="form-group">
            <label>Tribunal/Vara</label>
            <input type="text" v-model="newProcess.court" />
          </div>
          <div class="form-group">
            <label>Status</label>
            <select v-model="newProcess.status">
              <option value="ativo">Ativo</option>
              <option value="arquivado">Arquivado</option>
              <option value="suspenso">Suspenso</option>
            </select>
          </div>
          <div class="form-actions">
            <button type="button" @click="showNewProcessModal = false" class="btn-secondary">Cancelar</button>
            <button type="submit" class="btn-primary">Criar</button>
          </div>
        </form>
      </div>
    </div>

    <div v-if="showEditProcessModal" class="modal" @click.self="showEditProcessModal = false">
      <div class="modal-content">
        <h2>Editar Processo</h2>
        <form @submit.prevent="updateProcess">
          <div class="form-group">
            <label>Número do Processo*</label>
            <input type="text" v-model="editProcessData.process_number" required />
          </div>
          <div class="form-group">
            <label>Título*</label>
            <input type="text" v-model="editProcessData.title" required />
          </div>
          <div class="form-group">
            <label>Tribunal/Vara</label>
            <input type="text" v-model="editProcessData.court" />
          </div>
          <div class="form-group">
            <label>Status</label>
            <select v-model="editProcessData.status">
              <option value="ativo">Ativo</option>
              <option value="arquivado">Arquivado</option>
              <option value="suspenso">Suspenso</option>
            </select>
          </div>
          <div class="form-actions">
            <button type="button" @click="showEditProcessModal = false" class="btn-secondary">Cancelar</button>
            <button type="submit" class="btn-primary">Salvar</button>
          </div>
        </form>
      </div>
    </div>

    <div v-if="showNewMovementModal" class="modal" @click.self="showNewMovementModal = false">
      <div class="modal-content">
        <h2>Nova Movimentação</h2>
        <form @submit.prevent="createMovement">
          <div class="form-group">
            <label>Tipo*</label>
            <select v-model="newMovement.type" required>
              <option value="judicial">Judicial</option>
              <option value="administrativa">Administrativa</option>
            </select>
          </div>
          <div class="form-group">
            <label>Data*</label>
            <input type="datetime-local" v-model="newMovement.movement_date" required />
          </div>
          <div class="form-group">
            <label>Descrição*</label>
            <textarea v-model="newMovement.description" rows="4" required></textarea>
          </div>
          <div class="form-actions">
            <button type="button" @click="showNewMovementModal = false" class="btn-secondary">Cancelar</button>
            <button type="submit" class="btn-primary">Criar</button>
          </div>
        </form>
      </div>
    </div>

    <div v-if="showEditMovementModal" class="modal" @click.self="showEditMovementModal = false">
      <div class="modal-content">
        <h2>Editar Movimentação</h2>
        <form @submit.prevent="updateMovement">
          <div class="form-group">
            <label>Tipo*</label>
            <select v-model="editMovementData.type" required>
              <option value="judicial">Judicial</option>
              <option value="administrativa">Administrativa</option>
            </select>
          </div>
          <div class="form-group">
            <label>Data*</label>
            <input type="datetime-local" v-model="editMovementData.movement_date" required />
          </div>
          <div class="form-group">
            <label>Descrição*</label>
            <textarea v-model="editMovementData.description" rows="4" required></textarea>
          </div>
          <div class="form-actions">
            <button type="button" @click="showEditMovementModal = false" class="btn-secondary">Cancelar</button>
            <button type="submit" class="btn-primary">Salvar</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { supabase } from './lib/supabase'

const processes = ref([])
const selectedProcess = ref(null)
const movements = ref([])
const searchQuery = ref('')

const showNewProcessModal = ref(false)
const showEditProcessModal = ref(false)
const showNewMovementModal = ref(false)
const showEditMovementModal = ref(false)

const newProcess = ref({
  process_number: '',
  title: '',
  court: '',
  status: 'ativo'
})

const editProcessData = ref({})
const newMovement = ref({
  type: 'judicial',
  description: '',
  movement_date: new Date().toISOString().slice(0, 16)
})
const editMovementData = ref({})

const filteredProcesses = computed(() => {
  if (!searchQuery.value) return processes.value
  const query = searchQuery.value.toLowerCase()
  return processes.value.filter(p =>
    p.process_number.toLowerCase().includes(query) ||
    p.title.toLowerCase().includes(query) ||
    (p.court && p.court.toLowerCase().includes(query))
  )
})

async function loadProcesses() {
  const { data, error } = await supabase
    .from('judicial_processes')
    .select('*')
    .order('last_movement_date', { ascending: false, nullsFirst: false })
    .order('created_at', { ascending: false })

  if (error) {
    console.error('Error loading processes:', error)
    return
  }

  processes.value = data
}

async function selectProcess(process) {
  selectedProcess.value = process
  await loadMovements(process.id)
}

async function loadMovements(processId) {
  const { data, error } = await supabase
    .from('process_movements')
    .select('*')
    .eq('process_id', processId)
    .order('movement_date', { ascending: false })

  if (error) {
    console.error('Error loading movements:', error)
    return
  }

  movements.value = data
}

async function createProcess() {
  const { data, error } = await supabase
    .from('judicial_processes')
    .insert([newProcess.value])
    .select()

  if (error) {
    alert('Erro ao criar processo: ' + error.message)
    return
  }

  showNewProcessModal.value = false
  newProcess.value = {
    process_number: '',
    title: '',
    court: '',
    status: 'ativo'
  }

  await loadProcesses()
  if (data && data[0]) {
    await selectProcess(data[0])
  }
}

function openEditProcessModal() {
  editProcessData.value = { ...selectedProcess.value }
  showEditProcessModal.value = true
}

async function updateProcess() {
  const { error } = await supabase
    .from('judicial_processes')
    .update(editProcessData.value)
    .eq('id', selectedProcess.value.id)

  if (error) {
    alert('Erro ao atualizar processo: ' + error.message)
    return
  }

  showEditProcessModal.value = false
  await loadProcesses()
  const updated = processes.value.find(p => p.id === selectedProcess.value.id)
  if (updated) {
    selectedProcess.value = updated
  }
}

async function confirmDeleteProcess() {
  if (!confirm('Tem certeza que deseja excluir este processo e todas as suas movimentações?')) {
    return
  }

  const { error } = await supabase
    .from('judicial_processes')
    .delete()
    .eq('id', selectedProcess.value.id)

  if (error) {
    alert('Erro ao excluir processo: ' + error.message)
    return
  }

  selectedProcess.value = null
  movements.value = []
  await loadProcesses()
}

async function createMovement() {
  const { data, error } = await supabase
    .from('process_movements')
    .insert([{
      ...newMovement.value,
      process_id: selectedProcess.value.id
    }])
    .select()

  if (error) {
    alert('Erro ao criar movimentação: ' + error.message)
    return
  }

  const { error: updateError } = await supabase
    .from('judicial_processes')
    .update({ last_movement_date: newMovement.value.movement_date })
    .eq('id', selectedProcess.value.id)

  if (updateError) {
    console.error('Error updating last_movement_date:', updateError)
  }

  showNewMovementModal.value = false
  newMovement.value = {
    type: 'judicial',
    description: '',
    movement_date: new Date().toISOString().slice(0, 16)
  }

  await loadMovements(selectedProcess.value.id)
  await loadProcesses()
  const updated = processes.value.find(p => p.id === selectedProcess.value.id)
  if (updated) {
    selectedProcess.value = updated
  }
}

function editMovement(movement) {
  editMovementData.value = {
    id: movement.id,
    type: movement.type,
    description: movement.description,
    movement_date: new Date(movement.movement_date).toISOString().slice(0, 16)
  }
  showEditMovementModal.value = true
}

async function updateMovement() {
  const { error } = await supabase
    .from('process_movements')
    .update({
      type: editMovementData.value.type,
      description: editMovementData.value.description,
      movement_date: editMovementData.value.movement_date
    })
    .eq('id', editMovementData.value.id)

  if (error) {
    alert('Erro ao atualizar movimentação: ' + error.message)
    return
  }

  showEditMovementModal.value = false
  await loadMovements(selectedProcess.value.id)
}

async function confirmDeleteMovement(movement) {
  if (!confirm('Tem certeza que deseja excluir esta movimentação?')) {
    return
  }

  const { error } = await supabase
    .from('process_movements')
    .delete()
    .eq('id', movement.id)

  if (error) {
    alert('Erro ao excluir movimentação: ' + error.message)
    return
  }

  await loadMovements(selectedProcess.value.id)
}

function formatDate(dateString) {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleDateString('pt-BR')
}

function formatDateTime(dateString) {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}

async function seedSampleData() {
  const { data: existingProcesses } = await supabase
    .from('judicial_processes')
    .select('id')
    .limit(1)

  if (existingProcesses && existingProcesses.length > 0) {
    return
  }

  const sampleProcesses = [
    {
      process_number: '0001234-56.2024.8.26.0100',
      title: 'Ação de Cobrança - Empresa XYZ vs João Silva',
      court: '1ª Vara Cível - Fórum Central',
      status: 'ativo'
    },
    {
      process_number: '0007890-12.2024.8.26.0224',
      title: 'Ação Trabalhista - Maria Santos vs Construtora ABC',
      court: '5ª Vara do Trabalho - Guarulhos',
      status: 'ativo'
    },
    {
      process_number: '0003456-78.2023.8.26.0011',
      title: 'Inventário - Espólio de José Oliveira',
      court: '2ª Vara de Família - Pinheiros',
      status: 'ativo'
    },
    {
      process_number: '0009876-54.2023.8.26.0152',
      title: 'Ação de Despejo - Imobiliária Sigma vs Pedro Costa',
      court: '3ª Vara Cível - Osasco',
      status: 'arquivado'
    }
  ]

  const { data: insertedProcesses, error: processError } = await supabase
    .from('judicial_processes')
    .insert(sampleProcesses)
    .select()

  if (processError) {
    console.error('Error inserting sample processes:', processError)
    return
  }

  const sampleMovements = [
    {
      process_id: insertedProcesses[0].id,
      type: 'judicial',
      description: 'Distribuição do processo',
      movement_date: '2024-01-15T09:30:00'
    },
    {
      process_id: insertedProcesses[0].id,
      type: 'administrativa',
      description: 'Juntada de procuração do advogado da parte autora',
      movement_date: '2024-01-20T14:15:00'
    },
    {
      process_id: insertedProcesses[0].id,
      type: 'judicial',
      description: 'Determinado citação da parte requerida',
      movement_date: '2024-02-05T10:00:00'
    },
    {
      process_id: insertedProcesses[0].id,
      type: 'administrativa',
      description: 'Cumprido mandado de citação',
      movement_date: '2024-02-20T16:45:00'
    },
    {
      process_id: insertedProcesses[1].id,
      type: 'judicial',
      description: 'Reclamação trabalhista ajuizada',
      movement_date: '2024-03-10T11:00:00'
    },
    {
      process_id: insertedProcesses[1].id,
      type: 'judicial',
      description: 'Designada audiência inicial para 15/05/2024 às 14h',
      movement_date: '2024-03-25T09:30:00'
    },
    {
      process_id: insertedProcesses[1].id,
      type: 'administrativa',
      description: 'Juntada de documentos pela reclamante',
      movement_date: '2024-04-02T15:20:00'
    },
    {
      process_id: insertedProcesses[2].id,
      type: 'judicial',
      description: 'Abertura do inventário e nomeação de inventariante',
      movement_date: '2023-06-15T10:30:00'
    },
    {
      process_id: insertedProcesses[2].id,
      type: 'administrativa',
      description: 'Juntada de certidão de óbito e documentos dos herdeiros',
      movement_date: '2023-07-10T14:00:00'
    },
    {
      process_id: insertedProcesses[2].id,
      type: 'judicial',
      description: 'Apresentadas primeiras declarações',
      movement_date: '2023-09-20T11:15:00'
    },
    {
      process_id: insertedProcesses[3].id,
      type: 'judicial',
      description: 'Ação de despejo por falta de pagamento distribuída',
      movement_date: '2023-11-05T09:00:00'
    },
    {
      process_id: insertedProcesses[3].id,
      type: 'judicial',
      description: 'Sentença de procedência - despejo determinado',
      movement_date: '2024-01-30T16:00:00'
    },
    {
      process_id: insertedProcesses[3].id,
      type: 'administrativa',
      description: 'Imóvel desocupado voluntariamente',
      movement_date: '2024-02-15T10:00:00'
    },
    {
      process_id: insertedProcesses[3].id,
      type: 'judicial',
      description: 'Processo arquivado definitivamente',
      movement_date: '2024-03-01T14:30:00'
    }
  ]

  const { error: movementError } = await supabase
    .from('process_movements')
    .insert(sampleMovements)

  if (movementError) {
    console.error('Error inserting sample movements:', movementError)
    return
  }

  for (const process of insertedProcesses) {
    const processMovements = sampleMovements.filter(m => m.process_id === process.id)
    if (processMovements.length > 0) {
      const latestMovement = processMovements.sort((a, b) =>
        new Date(b.movement_date).getTime() - new Date(a.movement_date).getTime()
      )[0]

      await supabase
        .from('judicial_processes')
        .update({ last_movement_date: latestMovement.movement_date })
        .eq('id', process.id)
    }
  }
}

onMounted(async () => {
  await seedSampleData()
  await loadProcesses()
})
</script>

<style scoped>
#app {
  min-height: 100vh;
  background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 50%, #3b82f6 100%);
  position: relative;
}

#app::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background:
    radial-gradient(circle at 20% 50%, rgba(59, 130, 246, 0.3) 0%, transparent 50%),
    radial-gradient(circle at 80% 80%, rgba(37, 99, 235, 0.3) 0%, transparent 50%);
  pointer-events: none;
}

.container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
  position: relative;
  z-index: 1;
}

.app-header {
  margin-bottom: 24px;
  color: white;
}

.header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 16px;
}

.logo-icon {
  width: 48px;
  height: 48px;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.app-header h1 {
  margin: 0;
  font-size: 28px;
  font-weight: 700;
  letter-spacing: -0.5px;
}

.header-subtitle {
  margin: 4px 0 0 0;
  font-size: 14px;
  opacity: 0.9;
  font-weight: 400;
}

.content {
  display: grid;
  grid-template-columns: 380px 1fr;
  gap: 20px;
  height: calc(100vh - 120px);
}

.processes-list {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid rgba(255, 255, 255, 0.8);
}

.search-box {
  padding: 16px;
  border-bottom: 1px solid #e5e7eb;
  position: relative;
}

.search-icon {
  position: absolute;
  left: 28px;
  top: 50%;
  transform: translateY(-50%);
  pointer-events: none;
}

.search-input {
  width: 100%;
  padding: 11px 14px 11px 40px;
  border: 2px solid #e5e7eb;
  border-radius: 10px;
  font-size: 14px;
  transition: all 0.2s;
  background: #f9fafb;
}

.search-input:focus {
  outline: none;
  border-color: #3b82f6;
  background: white;
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}

.processes-items {
  flex: 1;
  overflow-y: auto;
}

.process-item {
  padding: 14px 16px;
  border-bottom: 1px solid #f3f4f6;
  cursor: pointer;
  transition: all 0.2s;
  display: flex;
  gap: 12px;
  align-items: flex-start;
}

.process-item:hover {
  background-color: #f9fafb;
}

.process-item.active {
  background: linear-gradient(90deg, #eff6ff 0%, #dbeafe 100%);
  border-left: 4px solid #3b82f6;
  padding-left: 12px;
}

.process-avatar {
  width: 44px;
  height: 44px;
  min-width: 44px;
  background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #2563eb;
  border: 2px solid #eff6ff;
}

.process-item.active .process-avatar {
  background: linear-gradient(135deg, #3b82f6 0%, #2563eb 100%);
  color: white;
  border-color: #60a5fa;
}

.process-info {
  flex: 1;
  min-width: 0;
}

.process-item-header {
  display: flex;
  justify-content: space-between;
  margin-bottom: 6px;
  gap: 8px;
}

.process-number {
  font-weight: 600;
  color: #1f2937;
  font-size: 12px;
  font-family: 'Courier New', monospace;
}

.process-date {
  font-size: 11px;
  color: #6b7280;
  white-space: nowrap;
}

.process-title {
  font-size: 14px;
  color: #111827;
  margin-bottom: 6px;
  font-weight: 600;
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.process-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
}

.process-court {
  font-size: 12px;
  color: #6b7280;
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
  flex: 1;
}

.process-status {
  font-size: 10px;
  font-weight: 600;
  text-transform: uppercase;
  padding: 3px 8px;
  border-radius: 6px;
  letter-spacing: 0.3px;
}

.process-status.ativo {
  background: #dcfce7;
  color: #166534;
}

.process-status.arquivado {
  background: #f3f4f6;
  color: #6b7280;
}

.process-status.suspenso {
  background: #fef3c7;
  color: #92400e;
}

.process-details {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid rgba(255, 255, 255, 0.8);
}

.details-header {
  padding: 28px;
  border-bottom: 2px solid #f3f4f6;
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  background: linear-gradient(135deg, #f8fafc 0%, #ffffff 100%);
}

.details-header-content {
  display: flex;
  gap: 16px;
  align-items: flex-start;
  flex: 1;
}

.details-icon {
  width: 56px;
  height: 56px;
  min-width: 56px;
  background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 2px solid #eff6ff;
}

.details-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}

.process-status-badge {
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
  padding: 5px 12px;
  border-radius: 8px;
  letter-spacing: 0.5px;
}

.process-status-badge.ativo {
  background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
  color: #166534;
  border: 1px solid #86efac;
}

.process-status-badge.arquivado {
  background: #f3f4f6;
  color: #6b7280;
  border: 1px solid #e5e7eb;
}

.process-status-badge.suspenso {
  background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
  color: #92400e;
  border: 1px solid #fcd34d;
}

.details-number {
  font-size: 13px;
  color: #6b7280;
  font-family: 'Courier New', monospace;
  font-weight: 500;
}

.details-header h2 {
  margin: 0 0 10px 0;
  font-size: 22px;
  color: #111827;
  font-weight: 700;
  line-height: 1.3;
}

.details-court {
  margin: 0;
  color: #6b7280;
  font-size: 14px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.details-actions {
  display: flex;
  gap: 10px;
}

.movements-section {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.movements-header {
  padding: 22px 28px;
  border-bottom: 2px solid #f3f4f6;
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: #fafbfc;
}

.movements-header h3 {
  margin: 0 0 2px 0;
  font-size: 17px;
  color: #111827;
  font-weight: 700;
}

.movements-count {
  margin: 0;
  font-size: 13px;
  color: #6b7280;
}

.movements-list {
  flex: 1;
  overflow-y: auto;
  padding: 20px 28px;
}

.movement-item {
  display: flex;
  gap: 14px;
  padding: 18px;
  background: linear-gradient(135deg, #ffffff 0%, #f9fafb 100%);
  border-radius: 12px;
  margin-bottom: 14px;
  align-items: flex-start;
  transition: all 0.3s;
  border: 1px solid #f3f4f6;
  position: relative;
}

.movement-item::before {
  content: '';
  position: absolute;
  left: 0;
  top: 0;
  bottom: 0;
  width: 4px;
  border-radius: 12px 0 0 12px;
  background: linear-gradient(180deg, #3b82f6 0%, #2563eb 100%);
  opacity: 0;
  transition: opacity 0.3s;
}

.movement-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
  border-color: #e5e7eb;
}

.movement-item:hover::before {
  opacity: 1;
}

.movement-icon {
  width: 42px;
  height: 42px;
  min-width: 42px;
  border-radius: 11px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 2px solid;
}

.movement-icon.judicial {
  background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
  color: #1e40af;
  border-color: #93c5fd;
}

.movement-icon.administrativa {
  background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
  color: #92400e;
  border-color: #fcd34d;
}

.movement-type-badge {
  position: absolute;
  top: 8px;
  right: 8px;
  padding: 4px 10px;
  border-radius: 8px;
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.movement-type-badge.judicial {
  background: #dbeafe;
  color: #1e40af;
}

.movement-type-badge.administrativa {
  background: #fef3c7;
  color: #92400e;
}

.movement-content {
  flex: 1;
  padding-right: 80px;
}

.movement-date {
  font-size: 12px;
  color: #6b7280;
  margin-bottom: 6px;
  font-weight: 500;
}

.movement-description {
  font-size: 14px;
  color: #1f2937;
  line-height: 1.6;
  font-weight: 400;
}

.movement-actions {
  display: flex;
  gap: 6px;
}

.btn-icon {
  background: #f3f4f6;
  border: 1px solid #e5e7eb;
  cursor: pointer;
  font-size: 16px;
  padding: 8px;
  border-radius: 8px;
  transition: all 0.2s;
  display: flex;
  align-items: center;
  justify-content: center;
}

.btn-icon:hover {
  background: #e5e7eb;
  transform: scale(1.05);
  border-color: #d1d5db;
}

.empty-details {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: #9ca3af;
  border: 1px solid rgba(255, 255, 255, 0.8);
  gap: 16px;
}

.empty-details h3 {
  margin: 0;
  font-size: 20px;
  color: #6b7280;
  font-weight: 600;
}

.empty-details p {
  margin: 0;
  font-size: 14px;
  color: #9ca3af;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #9ca3af;
}

.empty-state p {
  margin: 0;
  font-size: 14px;
}

.btn-primary {
  background: linear-gradient(135deg, #3b82f6 0%, #2563eb 100%);
  color: white;
  border: none;
  padding: 11px 22px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  box-shadow: 0 2px 8px rgba(37, 99, 235, 0.3);
  display: flex;
  align-items: center;
  gap: 8px;
}

.btn-primary:hover {
  background: linear-gradient(135deg, #2563eb 0%, #1e40af 100%);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.4);
}

.btn-primary:active {
  transform: translateY(0);
}

.btn-sm {
  padding: 8px 14px;
  font-size: 13px;
}

.btn-secondary {
  background: white;
  color: #374151;
  border: 2px solid #e5e7eb;
  padding: 9px 18px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  display: flex;
  align-items: center;
  gap: 8px;
}

.btn-secondary:hover {
  background: #f9fafb;
  border-color: #d1d5db;
  transform: translateY(-1px);
}

.btn-danger {
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
  color: white;
  border: none;
  padding: 9px 18px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  box-shadow: 0 2px 8px rgba(239, 68, 68, 0.3);
  display: flex;
  align-items: center;
  gap: 8px;
}

.btn-danger:hover {
  background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(239, 68, 68, 0.4);
}

.modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.6);
  backdrop-filter: blur(4px);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
  animation: fadeIn 0.2s;
}

@keyframes fadeIn {
  from {
    opacity: 0;
  }
  to {
    opacity: 1;
  }
}

.modal-content {
  background: white;
  padding: 36px;
  border-radius: 16px;
  width: 100%;
  max-width: 520px;
  max-height: 90vh;
  overflow-y: auto;
  animation: slideUp 0.3s;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(255, 255, 255, 0.5);
}

@keyframes slideUp {
  from {
    transform: translateY(20px);
    opacity: 0;
  }
  to {
    transform: translateY(0);
    opacity: 1;
  }
}

.modal-content h2 {
  margin: 0 0 28px 0;
  font-size: 22px;
  color: #111827;
  font-weight: 700;
}

.form-group {
  margin-bottom: 22px;
}

.form-group label {
  display: block;
  margin-bottom: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #374151;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 11px 14px;
  border: 2px solid #e5e7eb;
  border-radius: 10px;
  font-size: 14px;
  font-family: inherit;
  transition: all 0.2s;
  background: #f9fafb;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #3b82f6;
  background: white;
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}

.form-group textarea {
  resize: vertical;
  min-height: 100px;
}

.form-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
  margin-top: 28px;
  padding-top: 24px;
  border-top: 2px solid #f3f4f6;
}

@media (max-width: 1024px) {
  .content {
    grid-template-columns: 1fr;
    height: auto;
  }

  .processes-list {
    max-height: 400px;
  }

  .process-details {
    min-height: 500px;
  }
}
</style>
