package com.example.pocket.core

import java.time.LocalDate
import org.json.JSONArray
import org.json.JSONObject

fun encode(entries: List<Entry>): String {
    val array = JSONArray()
    for (e in entries) {
        array.put(
            JSONObject()
                .put("id", e.id)
                .put("cents", e.cents)
                .put("cat", e.cat)
                .put("note", e.note)
                .put("date", e.date.toString())
                .put("minute", e.minute),
        )
    }
    return JSONObject().put("version", 1).put("entries", array).toString()
}

/** Throws on anything unreadable; the caller reseeds. */
fun decode(text: String): List<Entry> {
    val array = JSONObject(text).getJSONArray("entries")
    return List(array.length()) { i ->
        val o = array.getJSONObject(i)
        val cat = o.getInt("cat")
        require(cat in Categories.indices)
        Entry(
            o.getLong("id"),
            o.getLong("cents"),
            cat,
            o.getString("note"),
            LocalDate.parse(o.getString("date")),
            o.getInt("minute"),
        )
    }.sortedWith(NewestFirst)
}
