package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Test

class RecentEmotesTest {
    private val kappa = emote("Kappa")
    private val pogChamp = emote("PogChamp")
    private val lul = emote("LUL")

    private fun emote(code: String) = Emote(code, code, "png", "https://example.com/$code.png")

    @Test
    fun putsTheNewestFirst() {
        assertEquals(listOf("b", "a"), withNewest(listOf("a"), "b", 3))
    }

    @Test
    fun movesAnEmoteSentAgainToTheFront() {
        assertEquals(listOf("c", "a", "b"), withNewest(listOf("a", "b", "c"), "c", 3))
    }

    @Test
    fun forgetsTheOldestPastTheLimit() {
        assertEquals(listOf("d", "a", "b"), withNewest(listOf("a", "b", "c"), "d", 3))
    }

    @Test
    fun showsRecentEmotesFromEveryPackInTheOrderTheyWereSent() {
        val packs = listOf(Pack("1", "First", listOf(kappa, pogChamp)), Pack("2", "Second", listOf(lul)))

        val recent = recentPack(packs, listOf(lul.imageUrl, kappa.imageUrl))

        assertEquals(listOf(lul, kappa), recent.emotes)
    }

    @Test
    fun showsAnEmoteSavedToSeveralPacksOnce() {
        val packs = listOf(Pack("1", "First", listOf(kappa)), Pack("2", "Second", listOf(kappa)))

        assertEquals(listOf(kappa), recentPack(packs, listOf(kappa.imageUrl)).emotes)
    }

    @Test
    fun dropsAnEmoteOnceNoPackHasIt() {
        val sent = listOf(lul.imageUrl, kappa.imageUrl)

        assertEquals(
            listOf(lul, kappa),
            recentPack(listOf(Pack("1", "First", listOf(kappa)), Pack("2", "Second", listOf(lul))), sent).emotes,
        )
        assertEquals(listOf(kappa), recentPack(listOf(Pack("1", "First", listOf(kappa))), sent).emotes)
    }

    @Test
    fun reopensOnTheRecentEmotesWhenTheyWereUsedLast() {
        val pack = Pack("1", "First", listOf(kappa))
        val recent = recentPack(listOf(pack), listOf(kappa.imageUrl))

        assertEquals(recent, packToShow(listOf(pack) + recent, RECENT_ID))
        assertEquals(pack, packToShow(listOf(pack) + recent, null))
    }
}
