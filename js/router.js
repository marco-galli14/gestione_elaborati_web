import { auth } from './auth.js';
import { Home } from './views/Home.js';
import { Login } from './views/Login.js';
import { NonTrovata } from './views/NonTrovata.js';

const {createRouter, createWebHashHistory } = VueRouter;

export const router = createRouter({
    history: createWebHashHistory(),
    routes: [
        { path: "/", component: Home, meta: { title: 'Home' } },
        { path: "/login", component: Login, meta: { title: 'Login' } },
        /**TODO */
        { path: "/:pathMatch(.*)*", component: NonTrovata }
    ]
});

router.beforeEach(to => {
    if (to.meta.requiresAuth && !auth.utente) {
        return "/login";
    }
});