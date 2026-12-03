import Navbar from '@/pages/Home/Components/Navbar'
import Hero from '@/pages/Home/Components/Hero'
import OurPurpose from '@/pages/Home/Components/OurPurpose'
import What from '@/pages/Home/Components/What'
import styles from '@/App.module.css'

function Home() {
    return (
        <>
            <div className={styles.homeIntro}>
                <Navbar />
                <div className={styles.homePageContent}>
                    <Hero />
                </div>
            </div>
            <div className={styles.homePageContent}>
                <OurPurpose />
                <What />
            </div>
        </>
    )
}

export default Home
