// Converts a hex number to components
// Credits to: https://stackoverflow.com/questions/5623838/rgb-to-hex-and-hex-to-rgb
function hexToRgb(hex) {
    var result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
    return result ? {
        r: parseInt(result[1], 16),
        g: parseInt(result[2], 16),
        b: parseInt(result[3], 16)
    } : null;
}


// Converts a single component to hex
// Credits to: https://stackoverflow.com/questions/5623838/rgb-to-hex-and-hex-to-rgb
function componentToHex(c) {
    const value = Number(c)
    if (Number.isNaN(value)) return "00"
    const hex = Math.max(0, Math.min(255, value)).toString(16)
    return hex.length == 1 ? "0" + hex : hex
}


// Converts 3 color compononents (rgb) to hex
// Credits to: https://stackoverflow.com/questions/5623838/rgb-to-hex-and-hex-to-rgb
function rgbToHex(r, g, b) {
    return "#" + componentToHex(r) + componentToHex(g) + componentToHex(b)
}


// Retrieves player coords and places them on the form input
function fillPlayerCoords() {
    fetch(`https://${GetParentResourceName()}/get_player_coords`, {
        method: 'POST',
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: JSON.stringify({})
    })
    .then(resp => resp.json())
    .then(coords => {
        document.getElementById("id_x").value = coords.x
        document.getElementById("id_y").value = coords.y
        document.getElementById("id_z").value = coords.z
    })
    .catch(err => console.log(err))
}


// Buils the DOM element of a marker
function buildMarkerElement(marker){
    const markerEl = document.createElement("div")
    markerEl.classList.add("marker", "label", `marker-${marker.id}`)

    markerEl.innerHTML = `
        <div class="data">
            <p class="marker_title">${marker.name}</p>
            <p class="marker_coords">${marker.pos}</p>
        </div>
        <button class="edit" onclick="loadEdit(${marker.id})">
            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none"
                stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
                class="icon icon-tabler icons-tabler-outline icon-tabler-pencil">
                <path stroke="none" d="M0 0h24v24H0z" fill="none" />
                <path d="M4 20h4l10.5 -10.5a2.828 2.828 0 1 0 -4 -4l-10.5 10.5v4" />
                <path d="M13.5 6.5l4 4" />
            </svg>
        </button>

        <button class="delete" onclick="showConfirmDelete(this, ${marker.id})" >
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
        </button>
    `

    return markerEl
}

// Language system
let LanguageEntries = {}

// Search for each element with lang-key=KEY and replaces it with its value
// Check lang/en.lua for examples
function loadLanguage(entries){
    LanguageEntries = entries
    // We also search inside the creation form
    const editTemplate = document.getElementById("section-edit")

    for (let key in entries) {
        // We get every elements that has the attribute
        const langElements = document.querySelectorAll(`[lang-key="${key}"]`)
        const placeholderLangElements = document.querySelectorAll(`[placeholder-lang-key="${key}"]`)

        const sectionLangElements = editTemplate.content.querySelectorAll(`[lang-key="${key}"]`)
        const sectionPlaceholderLangElements = editTemplate.content.querySelectorAll(`[placeholder-lang-key="${key}"]`)

        // For each element with lang key, we insert the value
        sectionLangElements.forEach(element => element.innerHTML = entries[key])
        langElements.forEach(element => element.innerHTML = entries[key])

        sectionPlaceholderLangElements.forEach(element => element.placeholder = entries[key])
        placeholderLangElements.forEach(element => element.placeholder = entries[key])
    }
}