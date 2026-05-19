const RESOURCE = (window.GetParentResourceName && window.GetParentResourceName()) || 'nex_itemwhitelist';

export async function nui(name, data = {}) {
    try {
        const res = await fetch(`https://${RESOURCE}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data)
        });
        return await res.json().catch(() => null);
    } catch (_err) {
        return null;
    }
}
