const dialog = document.querySelector('dialog')
for (const link of document.querySelectorAll('.shot,.proof')) {
  link.addEventListener('click', e => {
    if (!dialog.showModal || e.ctrlKey || e.metaKey) return
    e.preventDefault()
    const picture = dialog.querySelector('img')
    picture.src = link.href
    picture.alt = link.querySelector('img')?.alt || 'Sesiones de Control Room'
    dialog.querySelector('p').textContent = link.querySelector('span')?.textContent || 'Sesiones 4, 5 y 6 iniciadas por Scheduler en SRV-BP01.'
    dialog.showModal()
  })
}
const normalize = s => s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'')
document.querySelector('#query').addEventListener('input', e => {
  let count = 0
  for (const item of document.querySelectorAll('#list details')) {
    item.hidden = !normalize(item.textContent).includes(normalize(e.target.value.trim()))
    if (!item.hidden) count++
  }
  document.querySelector('[role=status]').textContent = count ? count + ' de 10' : 'Sin coincidencias. Probá con 1064 o WCF.'
})
