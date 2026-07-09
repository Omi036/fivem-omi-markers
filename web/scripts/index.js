const container = document.getElementsByClassName("container")[0]
const loader = document.getElementById('loader')
const searchbar = document.getElementById("searchbar")
const markersTemplate = document.getElementById("section-markers")

let loadedMarkers = {}

// NUI Operations and their functions
const Operations = {
    show: showMenu,
    hide: hideMenu,
    load_markers: appendMarkers,
    load_language: loadLanguage
}


// Receives NUI Messages and triggers them if found
window.addEventListener("message", event => {
    const data = event.data 
    const params = data.params ? data.params : []

    if(!Object.keys(Operations).includes(data.operation)) return
    Operations[data.operation](...params)
})


// Unloads every marker
function clearMarkersList() {
    loadedMarkers = {}
    document.getElementById("section-markers").content.replaceChildren()
}


// Returns markers that matches searchText
function filterMarkers(searchText) {
    const filteredMarkers = Object.values(loadedMarkers).filter(marker =>
        marker.name.toLowerCase().includes(searchText.toLowerCase())
    );
    return filteredMarkers;
}


// Renders the passed markers 
function renderMarkers(markers) {
    // First we clear the loader
    loader.innerHTML = "";

    // We build the DOM of each marker and add it to the loader
    markers.forEach(marker => {
        const markerEl = buildMarkerElement(marker);
        loader.appendChild(markerEl);
    });
}


// Normalizes and appends multiple markers
function appendMarkers(rawMarkers) {
    clearMarkersList()

    const markers = rawMarkers.map(marker => { 
        marker.pos = `${marker.pos_x}, ${marker.pos_y}, ${marker.pos_z}`
        marker.colorHex = rgbToHex(marker.color_r, marker.color_g, marker.color_b)
        return marker
    })

    if(!markers) return
    markers.forEach(appendMarker)
    loadAllMarkers()
}


// Fully loads a marker
function appendMarker(marker) {
    const markerEl = buildMarkerElement(marker)
    markersTemplate.content.appendChild(markerEl)
    loadedMarkers[marker.id] = marker
}


// Removes every 
function loadAllMarkers(){
    renderMarkers(Object.values(loadedMarkers));
}


// Shows the creation/edition form 
//   If id is not specified, it will show the create form
function loadEdit(id) {
    const editTemplate = document.getElementById("section-edit")
    if(!id) {
        loader.innerHTML = editTemplate.innerHTML
            .replaceAll("{{ID}}", null)
            .replaceAll("{{NAME}}", "")
            .replaceAll("{{TEXTURE}}", 1)
            .replaceAll("{{SIZE}}", 1)
            .replaceAll("{{COLOR}}", 0)
            .replaceAll("{{TRANSPARENCY}}", 200)
            .replaceAll("{{X}}", '0')
            .replaceAll("{{Y}}", '0')
            .replaceAll("{{Z}}", '0')
            .replaceAll("{{DISTANCE}}", '10')
            .replaceAll("{{JOB}}", '')

    } else {
        loader.innerHTML = editTemplate.innerHTML
            .replaceAll("{{ID}}", id)
            .replaceAll("{{NAME}}", loadedMarkers[id].name ?? "")
            .replaceAll("{{TEXTURE}}", loadedMarkers[id].texture ?? 1)
            .replaceAll("{{SIZE}}", loadedMarkers[id].size ?? 1)
            .replaceAll("{{COLOR}}", loadedMarkers[id].colorHex ?? 0)
            .replaceAll("{{TRANSPARENCY}}", loadedMarkers[id].transparency ?? 200)
            .replaceAll("{{X}}", loadedMarkers[id].pos_x ?? '')
            .replaceAll("{{Y}}", loadedMarkers[id].pos_y ?? '')
            .replaceAll("{{Z}}", loadedMarkers[id].pos_z ?? '')
            .replaceAll("{{DISTANCE}}", loadedMarkers[id].distance ?? '')
            .replaceAll("{{JOB}}", loadedMarkers[id].job ?? '')
    }

}


// Shows the marker menu
function showMenu() {
    container.classList.remove("hide")
    loadAllMarkers()
}


// Hides the marker menu
function hideMenu() {
    container.classList.add("hide")
}


// Inserts a new marker to db
function saveMarker(id){
    // Gathers all the values
    const name = document.getElementById("id_name")
    const texture = document.getElementById("id_texture")
    const size = document.getElementById("id_size")
    const color = document.getElementById("id_color")
    const transparency = document.getElementById("id_transparency")
    const x = document.getElementById("id_x")
    const y = document.getElementById("id_y")
    const z = document.getElementById("id_z")
    const distance = document.getElementById("id_distance")
    const job = document.getElementById("id_job")
    const error = document.getElementsByClassName("error")[0]

    // Checks that the values are valid
    if(!name.value) { error.textContent = LanguageEntries.error_missing_name ?? "Nombre faltante"; return }
    if(!x.value) { error.textContent = LanguageEntries.error_missing_x ?? "X faltante"; return }
    if(!y.value) { error.textContent = LanguageEntries.error_missing_y ?? "Y faltante"; return }
    if(!z.value) { error.textContent = LanguageEntries.error_missing_z ?? "Z faltante"; return }

    // Texture must be between 0-43
    const textureNum = parseInt(texture.value, 10)
    if(Number.isNaN(textureNum) || textureNum < 0 || textureNum > 43) {
        error.textContent = LanguageEntries.error_invalid_texture ?? "Textura inválida (0-43)"
        return
    }

    // Size must be at least 0.1
    const sizeNum = parseFloat(size.value, 10)
    if(Number.isNaN(sizeNum) || sizeNum < 0.1) {
        error.textContent = LanguageEntries.error_invalid_size ?? "Tamaño inválido (mínimo 0.1)"
        return
    }

    // Then we empty the error text
    error.textContent = ""

    // Form the database object
    const updated = {
        name: name.value,
        texture: textureNum,
        size: sizeNum,
        colorHex: color.value,
        color_r: hexToRgb(color.value).r,
        color_g: hexToRgb(color.value).g,
        color_b: hexToRgb(color.value).b,
        transparency: transparency.value,
        pos_x: x.value,
        pos_y: y.value,
        pos_z: z.value,
        distance: distance.value ?? 0,
        job: job.value || null
    }

    // If the id has already specified, we're editing
    if(id) {
        // We add a new loaded marker
        loadedMarkers[id].name = name.value
        loadedMarkers[id].texture = textureNum
        loadedMarkers[id].size = sizeNum
        loadedMarkers[id].colorHex = color.value
        loadedMarkers[id].coords = {}
        loadedMarkers[id].transparency = transparency.value
        loadedMarkers[id].coords.x = x.value
        loadedMarkers[id].coords.y = y.value
        loadedMarkers[id].coords.z = z.value
        loadedMarkers[id].distance = distance.value
        loadedMarkers[id].job = job.value || null

        fetch(`https://${GetParentResourceName()}/update_marker`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: JSON.stringify({ id, ...updated })
        })

    // If id hasnt been specified, we're creating a new marker
    } else {
        fetch(`https://${GetParentResourceName()}/save_marker`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: JSON.stringify(updated)
        })
    }
    

    showMenu()
}


// We listen \for escape button to close the menu
document.addEventListener("keyup", ev => {
    if( ev.key == 'Escape') {
        hideMenu()

        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json; charset=UTF-8',}
        })
    }
})


// Handles the delete button function
function showConfirmDelete(button, id) {

    // First we change the remove button to a confirm remove button
    button.disabled = true
    button.onclick = function() { removeMarker(id) }

    button.innerHTML = `
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="icon icon-tabler icons-tabler-outline icon-tabler-check">
	    <path stroke="none" d="M0 0h24v24H0z" fill="none" />
	    <path d="M5 12l5 5l10 -10" />
    </svg>
    `

    // We wait a second so the player notices the change and avoids misclick
    setTimeout(() => {
        button.disabled = false
    }, 1000)

    // Then we wait 4 seconds to revert to normal
    setTimeout(() => {
        if(!button) return
        
        button.onclick = function() { showConfirmDelete(button, id) }
        button.innerHTML = `
         <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none"
                stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
                class="icon icon-tabler icons-tabler-outline icon-tabler-trash">
                <path stroke="none" d="M0 0h24v24H0z" fill="none" />
                <path d="M4 7l16 0" />
                <path d="M10 11l0 6" />
                <path d="M14 11l0 6" />
                <path d="M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2 -2l1 -12" />
                <path d="M9 7v-3a1 1 0 0 1 1 -1h4a1 1 0 0 1 1 1v3" />
            </svg>
            `
    }, 4000)
}


// Removes a marker given its id
function removeMarker(id) {
    fetch(`https://${GetParentResourceName()}/delete_marker`, {
        method: 'POST',
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: JSON.stringify({ id })
    })
    .then(() => reload())
    .catch(err => console.log(err))
}


// We handle the search input change
searchbar.addEventListener("input", () => {
    // We get the query
    const searchText = searchbar.value.trim().toLowerCase();

    // And render the filtered markers given the search query
    const filteredMarkers = filterMarkers(searchText);
    renderMarkers(filteredMarkers);
});


// Reloads every marker
function reload(){
    // We clear everything firts
    clearMarkersList()
    loader.innerHTML = ""

    // And we request the markers to the server
    fetch(`https://${GetParentResourceName()}/request_markers`, {
        method: 'POST',
        headers: {'Content-Type': 'application/json; charset=UTF-8',}
    }).catch(err => {
        console.log(err)
    })
}


// Adds a reload button on the title logo
document.getElementsByClassName("title")[0].addEventListener("click", showMenu)

// And loads the menu for first time
reload()