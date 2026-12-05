import { Add, Edit } from '@mui/icons-material'
import {
  Button,
  Card,
  CardContent,
  Checkbox,
  Chip,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  FormControlLabel,
  FormGroup,
  IconButton,
  Stack,
  TextField,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'
import { api, type Ruta, type Sector } from '../api'
import { MensajeError, useAviso } from '../comun'
import { DIAS } from '../formato'

export function Rutas() {
  const { data, error } = useQuery({ queryKey: ['rutas'], queryFn: () => api<Ruta[]>('/rutas') })
  const [ruta, setRuta] = useState<Partial<Ruta> | null>(null)
  const [sector, setSector] = useState<Partial<Sector> | null>(null)

  return (
    <>
      <Stack direction="row" sx={{ justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h5">Rutas y sectores</Typography>
        <Button variant="contained" startIcon={<Add />} onClick={() => setRuta({ diasCobro: [], diasRepaso: [] })}>
          Nueva ruta
        </Button>
      </Stack>
      <MensajeError error={error} />
      <Stack spacing={2}>
        {data?.map((r) => (
          <Card key={r.id}>
            <CardContent>
              <Stack direction="row" sx={{ justifyContent: 'space-between' }}>
                <Typography variant="h6">
                  {r.nombre} <Typography component="span" color="text.secondary">· {r.grupoCobro}</Typography>
                </Typography>
                <IconButton onClick={() => setRuta(r)} aria-label="Editar ruta">
                  <Edit />
                </IconButton>
              </Stack>
              <Typography variant="body2">
                Cobro: {r.diasCobro.map((d) => DIAS[d]).join(', ') || '—'} · Repaso: {r.diasRepaso.map((d) => DIAS[d]).join(', ') || '—'}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Cobradores: {r.cobradores.map((c) => `${c.usuario.nombre} (${c.prefijoRecibo})`).join(', ') || 'ninguno'}
              </Typography>
              <Stack direction="row" spacing={1} useFlexGap sx={{ flexWrap: 'wrap', mt: 1 }}>
                {r.sectores.map((s) => (
                  <Chip key={s.id} label={`${s.orden}. ${s.nombre}`} onClick={() => setSector(s)} />
                ))}
                <Chip icon={<Add />} label="Sector" variant="outlined" onClick={() => setSector({ rutaId: r.id, orden: r.sectores.length })} />
              </Stack>
            </CardContent>
          </Card>
        ))}
      </Stack>
      {ruta && <FormRuta inicial={ruta} onCerrar={() => setRuta(null)} />}
      {sector && <FormSector inicial={sector} onCerrar={() => setSector(null)} />}
    </>
  )
}

function SelectorDias({ titulo, valor, onChange }: { titulo: string; valor: number[]; onChange: (d: number[]) => void }) {
  return (
    <>
      <Typography variant="subtitle2">{titulo}</Typography>
      <FormGroup row>
        {[1, 2, 3, 4, 5, 6, 7].map((d) => (
          <FormControlLabel
            key={d}
            label={DIAS[d]}
            control={
              <Checkbox checked={valor.includes(d)} onChange={(e) => onChange(e.target.checked ? [...valor, d].sort() : valor.filter((x) => x !== d))} />
            }
          />
        ))}
      </FormGroup>
    </>
  )
}

function FormRuta({ inicial, onCerrar }: { inicial: Partial<Ruta>; onCerrar: () => void }) {
  const qc = useQueryClient()
  const aviso = useAviso()
  const [f, setF] = useState({
    nombre: inicial.nombre ?? '',
    grupoCobro: inicial.grupoCobro ?? '',
    diasCobro: inicial.diasCobro ?? [],
    diasRepaso: inicial.diasRepaso ?? [],
  })
  const guardar = useMutation({
    mutationFn: () => (inicial.id ? api(`/rutas/${inicial.id}`, { metodo: 'PATCH', cuerpo: f }) : api('/rutas', { cuerpo: f })),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['rutas'] })
      aviso('Ruta guardada')
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="sm" fullWidth>
      <DialogTitle>{inicial.id ? 'Editar ruta' : 'Nueva ruta'}</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <TextField label="Nombre" value={f.nombre} onChange={(e) => setF({ ...f, nombre: e.target.value })} />
          <TextField label="Grupo de cobro" value={f.grupoCobro} onChange={(e) => setF({ ...f, grupoCobro: e.target.value })} />
          <SelectorDias titulo="Días de cobro" valor={f.diasCobro} onChange={(d) => setF({ ...f, diasCobro: d })} />
          <SelectorDias titulo="Días de repaso (solo se muestran quienes no pagaron)" valor={f.diasRepaso} onChange={(d) => setF({ ...f, diasRepaso: d })} />
        </Stack>
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={!f.nombre || !f.grupoCobro || guardar.isPending} onClick={() => guardar.mutate()}>
          Guardar
        </Button>
      </DialogActions>
    </Dialog>
  )
}

function FormSector({ inicial, onCerrar }: { inicial: Partial<Sector>; onCerrar: () => void }) {
  const qc = useQueryClient()
  const [f, setF] = useState({ nombre: inicial.nombre ?? '', orden: String(inicial.orden ?? 0) })
  const guardar = useMutation({
    mutationFn: () => {
      const cuerpo = { nombre: f.nombre, orden: Number(f.orden), rutaId: inicial.rutaId }
      return inicial.id ? api(`/sectores/${inicial.id}`, { metodo: 'PATCH', cuerpo }) : api('/sectores', { cuerpo })
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['rutas'] })
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="xs" fullWidth>
      <DialogTitle>{inicial.id ? 'Editar sector' : 'Nuevo sector'}</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <TextField label="Nombre" value={f.nombre} onChange={(e) => setF({ ...f, nombre: e.target.value })} autoFocus />
          <TextField type="number" label="Orden en el recorrido" value={f.orden} onChange={(e) => setF({ ...f, orden: e.target.value })} />
        </Stack>
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={!f.nombre || guardar.isPending} onClick={() => guardar.mutate()}>
          Guardar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
