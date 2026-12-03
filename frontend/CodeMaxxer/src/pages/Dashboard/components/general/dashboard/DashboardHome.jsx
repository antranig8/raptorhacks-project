import styles from '@dashboardStyles/pages/DashboardHome.module.css'
import Quadrant1 from './Quadrant1'
import Quadrant2 from './Quadrant2'
import Quadrant4 from './Quadrant4'
import { useEffect, useState } from 'react'
import supabase from '@utils/supabase'
import { privateApiUrl } from '@utils/api'

export default function DashboardHome() {

    const [userData, setUserData] = useState(null)

    useEffect(() => {

        const loadData = async () => {
            try {
                const { data: { session } } = await supabase.auth.getSession()

                const res = await fetch(`${privateApiUrl}/user_stats/`, {
                    method: 'GET',
                    headers: {
                        'Authorization': `Bearer ${session.access_token}`,
                    },
                })
                const data = await res.json()
                setUserData(data)
            } catch (err) {
                console.error("Fetch error:", err)
            }
        }

        void loadData()

    }, [])

    return (
        <section className={styles.container}>
            <div className={styles.grid}>
                <Quadrant1 userData={userData} />
                <Quadrant4 userData={userData} />
                <div className={styles.fullWidthItem}>
                    <Quadrant2 userData={userData} />
                </div>
            </div>
        </section>
    )
}
